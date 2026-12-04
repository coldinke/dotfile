"""Run with python3 tests/shell_parity.py on a host with Fish and Zsh."""
import os
import re
from pathlib import Path
import shlex
import shutil
import subprocess
import tempfile
import unittest


def fixture(home):
    repo = Path(__file__).resolve().parents[1]
    config = home / ".config"
    paths = subprocess.check_output(
        ["git", "ls-files", "-z", "--cached", "--others", "--exclude-standard", "--",
         "shell", "fish", "zsh", "atuin"], cwd=repo,
    )
    for name in filter(None, os.fsdecode(paths).split("\0")):
        source = repo / name
        if source.is_file():
            target = config / name
            target.parent.mkdir(parents=True, exist_ok=True)
            shutil.copy2(source, target)
    # Use the installed bindings, without starting Atuin's detached index worker
    # while the temporary home is being removed.
    bin_dir = home / ".local/bin"
    bin_dir.mkdir(parents=True)
    atuin = shutil.which("atuin")
    if atuin:
        shim = bin_dir / "atuin"
        shim.write_text("#!/bin/sh\n" + 'if [ "$1" = "__internal" ]; then exit 0; fi\n'
                        + f'exec {shlex.quote(atuin)} "$@"\n')
        shim.chmod(0o755)
    return {
        "HOME": str(home), "XDG_CONFIG_HOME": str(config),
        "ZDOTDIR": str(config / "zsh"), "TERM": "xterm-256color",
        "PATH": os.environ["PATH"],
    }


class ShellParity(unittest.TestCase):
    def test_git_sync_current_branch(self):
        for shell in ("fish", "zsh"):
            with self.subTest(shell=shell), tempfile.TemporaryDirectory() as temp:
                home = Path(temp).resolve()
                env = fixture(home)
                env.update(GIT_CONFIG_NOSYSTEM="1", GIT_TERMINAL_PROMPT="0",
                           GIT_AUTHOR_NAME="Alias Test", GIT_AUTHOR_EMAIL="alias@example.invalid",
                           GIT_COMMITTER_NAME="Alias Test", GIT_COMMITTER_EMAIL="alias@example.invalid")

                def git(*args):
                    return subprocess.check_output(["git", *args], cwd=home, env=env,
                                                   text=True, stderr=subprocess.PIPE).strip()

                def run(command, check=True):
                    return subprocess.run([shell, "-ic", command], cwd=home, env=env,
                                          capture_output=True, text=True, check=check, timeout=15)

                origin = home / "origin.git"
                publish = home / "publish.git"
                git("init", "-q", "--bare", str(origin))
                git("init", "-q", "--bare", str(publish))
                git("init", "-q", "-b", "topic/work")
                git("commit", "--allow-empty", "-qm", "initial")
                git("branch", "another-branch")
                git("remote", "add", "origin", str(origin))
                git("remote", "add", "publish", str(publish))
                git("config", "push.default", "matching")
                run("gp")
                initial = git("rev-parse", "HEAD")
                self.assertEqual(git("--git-dir=" + str(origin), "rev-parse", "topic/work"), initial)
                self.assertEqual(git("--git-dir=" + str(origin), "for-each-ref", "--format=%(refname)"),
                                 "refs/heads/topic/work")
                self.assertEqual(git("rev-parse", "--abbrev-ref", "@{upstream}"), "origin/topic/work")

                donor = str(home / "donor")
                git("clone", "-q", "--branch", "topic/work", str(origin), donor)
                git("-C", donor, "commit", "--allow-empty", "-qm", "remote change")
                git("-C", donor, "push", "origin", "HEAD")
                run("gl --ff-only")
                pulled = git("rev-parse", "HEAD")
                self.assertEqual(pulled, git("-C", donor, "rev-parse", "HEAD"))
                self.assertNotEqual(pulled, initial)

                git("config", "remote.pushDefault", "publish")
                run("gp")
                self.assertEqual(git("--git-dir=" + str(publish), "rev-parse", "topic/work"), pulled)
                self.assertEqual(git("rev-parse", "--abbrev-ref", "@{upstream}"), "origin/topic/work")
                git("config", "branch.topic/work.pushRemote", "origin")
                git("commit", "--allow-empty", "-qm", "local change")
                run("gp")
                current = git("rev-parse", "HEAD")
                self.assertEqual(git("--git-dir=" + str(origin), "rev-parse", "topic/work"), current)
                self.assertEqual(git("--git-dir=" + str(publish), "rev-parse", "topic/work"), pulled)
                run("gp publish")
                self.assertEqual(git("--git-dir=" + str(publish), "rev-parse", "topic/work"), current)

                git("--git-dir=" + str(origin), "update-ref", "refs/heads/base", pulled)
                git("config", "branch.topic/work.merge", "refs/heads/base")
                git("commit", "--allow-empty", "-qm", "same-name destination")
                run("gp")
                self.assertEqual(git("--git-dir=" + str(origin), "rev-parse", "topic/work"),
                                 git("rev-parse", "HEAD"))
                self.assertEqual(git("--git-dir=" + str(origin), "rev-parse", "base"), pulled)
                git("switch", "--detach")
                self.assertNotEqual(run("gp", check=False).returncode, 0)

    def test_git_diff_patch_and_exit_status(self):
        with tempfile.TemporaryDirectory() as temp:
            home = Path(temp).resolve()
            env = fixture(home)
            gd = Path(env["XDG_CONFIG_HOME"]) / "shell/bin/gd"
            subprocess.run(["git", "init", "-q"], env=env, cwd=home, check=True)
            path = "staged file"
            (home / path).write_text("added line\n")
            subprocess.run(["git", "add", "--", path], env=env, cwd=home, check=True)
            args = ["--staged", "--", path]
            patch = subprocess.check_output([gd, *args], env=env, cwd=home)
            self.assertEqual(patch, subprocess.check_output(["git", "diff", *args], env=env, cwd=home))
            subprocess.run(["git", "apply", "--reverse", "--check"], input=patch, env=env, cwd=home, check=True)
            self.assertEqual(subprocess.run([gd, "--quiet", *args], env=env, cwd=home).returncode, 1)
            self.assertEqual(subprocess.run([gd, "--quiet"], env=env, cwd=home).returncode, 0)

    def test_branch_picker_requires_branches(self):
        with tempfile.TemporaryDirectory() as temp:
            home = Path(temp).resolve()
            env = fixture(home)
            fco = Path(env["XDG_CONFIG_HOME"]) / "shell/bin/fco"
            picker = home / ".local/bin/fzf"
            picker.write_text('#!/bin/sh\ntouch "$HOME/picker-opened"\nexit 130\n')
            picker.chmod(0o755)
            env["PATH"] = str(picker.parent) + os.pathsep + env["PATH"]
            outside = subprocess.run([fco], env=env, cwd=home, capture_output=True)
            git = subprocess.run(["git", "for-each-ref"], env=env, cwd=home, capture_output=True)
            self.assertNotEqual(git.returncode, 0)
            self.assertEqual(outside.returncode, git.returncode)
            subprocess.run(["git", "init", "-q"], env=env, cwd=home, check=True)
            empty = subprocess.run([fco], env=env, cwd=home, capture_output=True)
            self.assertEqual(empty.returncode, 1)
            self.assertIn(b"no branches to select", empty.stderr)
            self.assertFalse((home / "picker-opened").exists())

    def test_file_and_disk_views(self):
        with tempfile.TemporaryDirectory() as temp:
            home = Path(temp).resolve()
            env = fixture(home)
            data = b"one\x00\xff\r\nlast"
            (home / "sample file").write_bytes(data)
            for name in ("bat", "dust", "duf"):
                stub = home / ".local/bin" / name
                stub.write_text('#!/bin/sh\nprintf "%s\\n" "${0##*/}" "$@" >> "$HOME/viewers"\n')
                stub.chmod(0o755)

            cases = home / "view-cases"
            cases.write_text("""
                cat 'sample file' &&
                du 'sample file' &&
                df . &&
                du -sh 'sample file' &&
                df -h . &&
                cat -n 'sample file' &&
                cat < 'sample file' &&
                cat 'sample file' > copy &&
                cat 'sample file' | command cat > piped &&
                du 'sample file' > blocks &&
                df . > space
            """)
            master, slave = os.openpty()
            try:
                env["VIEW_TTY"] = os.ttyname(slave)
                for shell in ("fish", "zsh"):
                    with self.subTest(shell=shell):
                        trace = home / "viewers"
                        trace.write_text("")
                        subprocess.run([shell, "-ic", 'source "$HOME/view-cases" < "$VIEW_TTY" > "$VIEW_TTY"'],
                                       cwd=home, env=env, capture_output=True, check=True, timeout=15)
                        self.assertEqual(trace.read_text().splitlines(),
                                         ["bat", "--paging=never", "--style=plain", "--", "sample file",
                                          "dust", "sample file", "duf", "."])
                        self.assertEqual((home / "copy").read_bytes(), data)
                        self.assertEqual((home / "piped").read_bytes(), data)
                        self.assertIn("sample file", (home / "blocks").read_text())
                        self.assertIn("Filesystem", (home / "space").read_text())
            finally:
                os.close(slave)
                os.close(master)

    def test_listing_hidden_entries(self):
        with tempfile.TemporaryDirectory() as temp:
            home = Path(temp).resolve()
            env = fixture(home)
            listing = home / "listing test"
            listing.mkdir()
            (listing / "visible").touch()
            (listing / ".hidden-file").touch()
            (listing / ".hidden-dir").mkdir()

            for shell in ("fish", "zsh"):
                for alias in ("ls", "ll", "la"):
                    with self.subTest(shell=shell, alias=alias):
                        result = subprocess.run([shell, "-ic", f"{alias} 'listing test'"],
                                                env=env, cwd=home, text=True,
                                                capture_output=True, check=True)
                        self.assertIn("visible", result.stdout)
                        for name in (".hidden-file", ".hidden-dir"):
                            self.assertEqual(name in result.stdout, alias == "la", result.stdout)
                        self.assertNotRegex(result.stdout, r"(?m)(?:^|\s)\.{1,2}/?$")

    def test_interactive_commands(self):
        with tempfile.TemporaryDirectory() as temp:
            home = Path(temp).resolve()
            env = fixture(home)
            bin_dir = home / ".local/bin"
            for name in ("git", "ssh", "ghostty", "test-editor"):
                stub = bin_dir / name
                stub.write_text('#!/bin/sh\nprintf "<%s> " "$@"\nprintf "\\n"\n')
                stub.chmod(0o755)
            fzf = bin_dir / "fzf"
            fzf.write_text('#!/bin/sh\ncase "$1" in --fish|--zsh) exit 0;; esac\nprintf "%s\\n" "$PICK"\n')
            fzf.chmod(0o755)
            env["FZF_DEFAULT_OPTS"] = "--reverse"
            script = """
                echo BEGIN
                gl
                gl --rebase
                gp
                gp origin
                glog -1 -- 'file with spaces'
                gd --staged README.md
                mkcd 'directory with spaces' && pwd
                proxy on 00080
                proxy on 65535 >/dev/null 2>&1 || echo rejected
                proxy
                proxy on 65535 65535
                proxy off
                proxy help
                printf '%s|%s|%s\\n' "$EDITOR" "$FZF_DEFAULT_OPTS" "$GOPATH"
                export EDITOR=test-editor
                export PICK='file with spaces'
                fe
                export PICK=refs/heads/topic
                fco
                tssh local-test 'project one'
                env TERM=xterm-ghostty tssh ghost-host
            """
            outputs = []
            for shell in ("zsh", "fish"):
                result = subprocess.run([shell, "-ic", script], cwd=home, env=env,
                                        text=True, capture_output=True, check=True)
                output = result.stdout.split("BEGIN\n", 1)[1]
                self.assertIn("<pull> \n", output)
                self.assertIn("<pull> <--rebase>", output)
                self.assertIn("<-c> <push.default=current> <-c> <push.autoSetupRemote=true> <push> \n", output)
                self.assertIn("<-c> <push.default=current> <-c> <push.autoSetupRemote=true> <push> <origin>", output)
                self.assertIn("<log> <--graph> <--pretty=format:%Cred%h%Creset %an: %s", output)
                self.assertIn("<--date=relative> <-1> <--> <file with spaces>", output)
                self.assertIn("<diff> <--staged> <README.md>", output)
                self.assertIn(str(home / "directory with spaces"), output)
                self.assertIn("[OK] Proxy enabled (HTTP: 127.0.0.1:80, SOCKS5: 127.0.0.1:81)\n", output)
                self.assertEqual(output.count("Proxy: ON (3/3)\n"), 3)
                self.assertEqual(output.count("  socks5:  socks5://127.0.0.1:81\n"), 2)
                self.assertIn("rejected\n", output)
                self.assertIn("  socks5:  socks5://127.0.0.1:65535\n", output)
                self.assertIn("[OK] Proxy disabled\nProxy: OFF (0/3)\n", output)
                self.assertIn("  socks5:  (not set)\n", output)
                self.assertIn(f"vim|--reverse|{home}/go", output)
                self.assertIn("<--> <file with spaces>", output)
                self.assertIn("<switch> <--> <topic>", output)
                self.assertIn("<tmux new-session -A -s 'project one'>", output)
                self.assertIn("<+ssh> <--> <-t> <--> <ghost-host> <tmux new-session -A -s 'main'>", output)
                outputs.append(output)
            self.assertEqual(*outputs)

    def test_modular_dropins_override_defaults(self):
        with tempfile.TemporaryDirectory() as temp:
            home = Path(temp).resolve()
            env = fixture(home)
            config = Path(env["XDG_CONFIG_HOME"])
            (config / "zsh/conf.d").mkdir(parents=True, exist_ok=True)
            (config / "fish/conf.d").mkdir(parents=True, exist_ok=True)
            (config / "zsh/conf.d/90-custom.zsh").write_text("export EDITOR=custom-editor\n")
            (config / "fish/conf.d/90-custom.fish").write_text("set -gx EDITOR custom-editor\n")
            for shell in ("zsh", "fish"):
                with self.subTest(shell=shell):
                    result = subprocess.run([shell, "-ic", 'echo "$EDITOR"'], env=env, cwd=home,
                                            text=True, capture_output=True, check=True)
                    self.assertEqual(result.stdout.strip(), "custom-editor")

    @unittest.skipUnless(shutil.which("fzf") and shutil.which("atuin"),
                         "install fzf and Atuin to verify live key bindings")
    def test_real_bindings_prompt_and_development_paths(self):
        with tempfile.TemporaryDirectory() as temp:
            home = Path(temp).resolve()
            env = fixture(home)
            env["SSH_CONNECTION"] = "test"
            paths = ("go/bin", ".cargo/bin", "Android/Sdk/platform-tools", ".local/share/pnpm")
            for path in paths:
                (home / path).mkdir(parents=True)
            subprocess.run(["git", "init", "-q", "-b", "par%ity"], cwd=home, check=True)
            inspect = {
                "zsh": """bindkey '^R'; bindkey '^T'; bindkey '^[c'; _dotfiles_prompt_precmd; print -P "$PROMPT"; echo""",
                "fish": "bind ctrl-r; bind ctrl-t; bind alt-c; fish_prompt; echo",
            }
            for shell, command in inspect.items():
                with self.subTest(shell=shell):
                    script = command + """; echo "$EDITOR"; echo "$PATH"; echo "$FZF_CTRL_T_OPTS"; echo "$FZF_ALT_C_OPTS" """
                    result = subprocess.run([shell, "-ic", script], env=env, cwd=home,
                                            text=True, capture_output=True, check=True)
                    output = re.sub(r"\x1b\[[0-9;]*m", "", result.stdout)
                    keys = ("^R", "^T", "^[c") if shell == "zsh" else ("ctrl-r", "ctrl-t", "alt-c")
                    for key, widget in zip(keys, ("atuin", "fzf-file-widget", "fzf-cd-widget")):
                        self.assertTrue(any(key in line and widget in line for line in output.splitlines()), output)
                    self.assertIn("~ par%ity", output)
                    self.assertIn("❯ ", output)
                    self.assertIn("nvim" if shutil.which("nvim") else "vim", output.splitlines())
                    for path in paths:
                        self.assertIn(str(home / path), output)
                    for tool, preview in (("bat", "bat -n"), ("tree", "tree -C")):
                        if shutil.which(tool):
                            self.assertIn(preview, output)


if __name__ == "__main__":
    unittest.main()
