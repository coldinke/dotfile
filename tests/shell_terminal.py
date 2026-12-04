"""Exercise the real interactive widgets in a private tmux server."""
from pathlib import Path
import shutil
import subprocess
import tempfile
import time
import unittest

from shell_parity import fixture


@unittest.skipUnless(all(shutil.which(tool) for tool in ("tmux", "fzf", "atuin")),
                     "install tmux, fzf and Atuin for terminal acceptance")
class TerminalParity(unittest.TestCase):
    def test_file_directory_and_history_selection(self):
        for shell in ("fish", "zsh"):
            with self.subTest(shell=shell), tempfile.TemporaryDirectory() as temp:
                self.check_widgets(shell, Path(temp).resolve())

    def check_widgets(self, shell, home):
        env = fixture(home)
        env.update(SHELL=shutil.which(shell), ATUIN_TMUX_POPUP="false")
        config = Path(env["XDG_CONFIG_HOME"]) / "tmux/tmux.conf"
        config.parent.mkdir()
        shutil.copy2(Path(__file__).resolve().parents[1] / "tmux/tmux.conf", config)
        tmux = ["tmux", "-S", str(home / "socket"), "-f", str(config)]
        work = home / "work"
        work.mkdir()
        (work / "needle file.txt").touch()
        (work / "needle-dir").mkdir()

        def run(*args):
            return subprocess.check_output([*tmux, *args], env=env, text=True)

        def pane():
            return run("capture-pane", "-p")

        def wait_for(check, label):
            deadline = time.monotonic() + 10
            while time.monotonic() < deadline:
                if check():
                    return
                time.sleep(0.08)
            self.fail(f"{label} timed out in {shell}:\\n{pane()}")

        def text(value):
            run("send-keys", "-l", value)

        def keys(*values):
            run("send-keys", *values)

        run("new-session", "-d", "-x", "120", "-y", "32", "-c", str(work), env["SHELL"], "-il")
        try:
            wait_for(lambda: "~/work" in pane() and "❯" in pane(), "prompt")
            text("printf '%s' ")
            keys("C-t")
            wait_for(lambda: "needle file.txt" in pane(), "file picker")
            text("needle file")
            time.sleep(0.25)  # Allow the fuzzy matcher to update the selected row.
            keys("Enter")
            wait_for(lambda: "❯ printf" in pane() and "needle" in pane(), "file inserted")
            text(" > selected.txt")
            keys("Enter")
            selected = work / "selected.txt"
            wait_for(lambda: selected.exists() and selected.read_text().removeprefix("./") == "needle file.txt",
                     "filename with spaces")

            keys("Escape", "c")
            wait_for(lambda: "needle-dir" in pane(), "directory picker")
            text("needle-dir")
            time.sleep(0.25)
            keys("Enter")
            wait_for(lambda: "~/work/needle-dir" in pane(), "directory changed")

            marker = "parity-history-702019"
            text("echo " + marker)
            keys("Enter")
            wait_for(lambda: pane().count(marker) >= 2, "history recorded")
            keys("C-r")
            time.sleep(0.5)
            text(marker)
            time.sleep(0.4)
            keys("Enter")
            time.sleep(0.35)
            text(" > recalled.txt")
            keys("Enter")
            recalled = work / "needle-dir/recalled.txt"
            wait_for(lambda: recalled.exists() and recalled.read_text().strip() == marker, "history recalled")
        finally:
            run("kill-server")
