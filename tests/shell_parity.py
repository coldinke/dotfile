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
    def test_interactive_commands(self):
        with tempfile.TemporaryDirectory() as temp:
            home = Path(temp).resolve()
            env = fixture(home)
            bin_dir = home / ".local/bin"
            for name in ("git", "ssh", "test-editor"):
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
                gp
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
            """
            outputs = []
            for shell in ("zsh", "fish"):
                result = subprocess.run([shell, "-ic", script], cwd=home, env=env,
                                        text=True, capture_output=True, check=True)
                output = result.stdout.split("BEGIN\n", 1)[1]
                self.assertIn("<pull> <--prune>", output)
                self.assertIn("<push> <origin> <HEAD>", output)
                self.assertIn(str(home / "directory with spaces"), output)
                self.assertEqual(output.count("SOCKS5: socks5://127.0.0.1:81\n"), 2)
                self.assertIn("rejected\n", output)
                self.assertIn("SOCKS5: socks5://127.0.0.1:65535", output)
                self.assertIn("SOCKS5: (not set)", output)
                self.assertIn(f"vim|--reverse|{home}/go", output)
                self.assertIn("<--> <file with spaces>", output)
                self.assertIn("<switch> <--> <topic>", output)
                self.assertIn("<tmux new-session -A -s 'project one'>", output)
                outputs.append(output)
            self.assertEqual(*outputs)

    def test_local_overrides_load_last(self):
        with tempfile.TemporaryDirectory() as temp:
            home = Path(temp).resolve()
            env = fixture(home)
            config = Path(env["XDG_CONFIG_HOME"])
            (config / "zsh/local.zsh").write_text("export EDITOR=local-editor\n")
            (config / "fish/local.fish").write_text("set -gx EDITOR local-editor\n")
            for shell in ("zsh", "fish"):
                with self.subTest(shell=shell):
                    result = subprocess.run([shell, "-ic", 'echo "$EDITOR"'], env=env, cwd=home,
                                            text=True, capture_output=True, check=True)
                    self.assertEqual(result.stdout.strip(), "local-editor")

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
                "zsh": """bindkey '^R'; bindkey '^T'; bindkey '^[c'; print -P "$PROMPT"; print -P "$RPROMPT" """,
                "fish": "bind ctrl-r; bind ctrl-t; bind alt-c; fish_prompt; echo; fish_right_prompt; echo",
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
                    self.assertIn("~ > ", output)
                    self.assertIn("(par%ity)", output)
                    self.assertIn("nvim" if shutil.which("nvim") else "vim", output.splitlines())
                    for path in paths:
                        self.assertIn(str(home / path), output)
                    for tool, preview in (("bat", "bat -n"), ("tree", "tree -C")):
                        if shutil.which(tool):
                            self.assertIn(preview, output)


if __name__ == "__main__":
    unittest.main()
