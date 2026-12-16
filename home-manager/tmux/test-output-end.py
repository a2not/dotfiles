"""Run outside the Pi sandbox: python3 home-manager/tmux/test-output-end.py."""

import os
from pathlib import Path
import shlex
import subprocess
import tempfile
import time
import unittest


class OutputEndTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.temp = tempfile.TemporaryDirectory(prefix="tmux-output-end-test-")
        cls.socket = str(Path(cls.temp.name) / "socket")
        cls.base = ["tmux", "-S", cls.socket]
        cls.env = dict(os.environ, TMUX=f"{cls.socket},0,0")
        cls.script = Path(__file__).with_name("output-end.sh").resolve()
        fixture = Path(cls.temp.name) / "fixture.sh"
        fixture.write_text(
            "printf '%s\\n' " + " ".join(["history"] * 30) + "\n"
            "printf '\\033]133;A\\033\\\\STARSHIP-FIRST\\n$ first\\n'\n"
            "printf '\\033]133;C\\033\\\\one-1\\none-2\\nshared-final\\n'\n"
            "printf '\\033]133;D;0\\033\\\\\\033]133;A\\033\\\\STARSHIP-SECOND\\n$ second\\n'\n"
            "printf '\\033]133;C\\033\\\\two-1\\nshared-final\\n'\n"
            "printf '\\033]133;D;0\\033\\\\\\033]133;A\\033\\\\STARSHIP-THIRD\\n$ third\\n'\n"
            "printf '\\033]133;C\\033\\\\" + "W" * 40 + "界abc\\n'\n"
            "printf '\\033]133;D;0\\033\\\\\\033]133;A\\033\\\\STARSHIP-LAST\\n$ waiting'\n"
            "sleep 120\n"
        )
        try:
            cls.tmux(
                "-f", "/dev/null", "new-session", "-d", "-s", "test",
                "-x", "40", "-y", "12", f"exec bash {shlex.quote(str(fixture))}",
            )
            cls.tmux("set-option", "-w", "-t", "test:", "mode-keys", "vi")
            deadline = time.monotonic() + 5
            while "$ waiting" not in cls.tmux("capture-pane", "-p", "-t", "test:"):
                if time.monotonic() >= deadline:
                    raise RuntimeError("Fixture output did not arrive")
                time.sleep(0.05)
        except BaseException:
            cls.tearDownClass()
            raise

    @classmethod
    def tearDownClass(cls):
        subprocess.run(cls.base + ["kill-server"], capture_output=True)
        cls.temp.cleanup()

    @classmethod
    def tmux(cls, *args):
        return subprocess.check_output(cls.base + list(args), text=True).rstrip("\n")

    def move(self, command, count=1):
        self.tmux("send-keys", "-t", "test:", "-N", str(count), "-X", command)

    def setUp(self):
        self.tmux("copy-mode", "-t", "test:")
        self.move("history-top")

    def tearDown(self):
        self.move("cancel")
        self.tmux("delete-buffer", "-a")

    def position(self):
        fields = self.tmux(
            "display-message", "-p", "-t", "test:",
            "#{copy_cursor_x} #{copy_cursor_y} #{scroll_position} #{history_size}",
        )
        x, y, scroll, history = map(int, fields.split())
        return x, history + y - scroll

    def place(self, line, x=0):
        self.move("history-top")
        self.move("cursor-down", line)
        self.move("start-of-line")
        if x:
            self.move("cursor-right", x)

    def output_end(self):
        pane = self.tmux("display-message", "-p", "-t", "test:", "#{pane_id}")
        subprocess.run(
            ["bash", "-euo", "pipefail", str(self.script), pane],
            env=self.env, check=True, timeout=5,
        )
        self.assertEqual(self.tmux("display-message", "-p", "-t", "test:", "#{pane_mode}"), "copy-mode")
        self.assertEqual(self.tmux("list-buffers"), "")

    def test_ctrl_o_includes_command_and_output_but_excludes_starship(self):
        self.tmux("source-file", str(self.script.with_name("tmux.conf")))
        self.place(32)
        self.tmux("send-keys", "-t", "test:", "C-o")
        self.assertEqual(self.position(), (2, 31))
        self.move("begin-selection")
        self.output_end()
        self.move("copy-selection")
        self.assertEqual(self.tmux("show-buffer"), "first\none-1\none-2\nshared-final")

    def test_repeated_ctrl_o_moves_to_previous_command(self):
        self.tmux("source-file", str(self.script.with_name("tmux.conf")))
        self.place(37)
        self.tmux("send-keys", "-t", "test:", "C-o")
        self.assertEqual(self.position(), (2, 36))
        self.tmux("send-keys", "-t", "test:", "C-o")
        self.assertEqual(self.position(), (2, 31))

    def test_current_output_end_preserves_selection_and_excludes_prompt(self):
        self.place(32)
        self.move("begin-selection")
        self.output_end()
        self.assertEqual(self.position()[1], 34)
        self.move("copy-selection")
        self.assertEqual(self.tmux("show-buffer"), "one-1\none-2\nshared-final")

    def test_repeated_press_advances_to_next_output_end(self):
        self.place(32)
        self.move("begin-selection")
        self.output_end()
        self.output_end()
        self.assertEqual(self.position()[1], 38)
        self.move("copy-selection")
        self.assertEqual(
            self.tmux("show-buffer"),
            "one-1\none-2\nshared-final\nSTARSHIP-SECOND\n$ second\ntwo-1\nshared-final",
        )

    def test_any_column_on_last_line_advances(self):
        self.place(34, 3)
        self.output_end()
        self.assertEqual(self.position()[1], 38)

    def test_advances_to_wrapped_output_end(self):
        self.place(38, 3)
        self.output_end()
        self.assertEqual(self.position()[1], 42)

    def test_wrapped_last_output_without_later_command_stays_put(self):
        self.place(42, 3)
        self.move("begin-selection")
        self.output_end()
        self.assertEqual(self.position(), (3, 42))
        self.assertEqual(self.tmux("display-message", "-p", "-t", "test:", "#{selection_start_x}"), "3")

    def test_wide_character_last_output_restores_cell_column(self):
        self.place(42)
        self.move("cursor-right")
        self.assertEqual(self.position(), (2, 42))
        self.output_end()
        self.assertEqual(self.position(), (2, 42))

    def test_missing_next_prompt_stays_put(self):
        self.place(44, 2)
        self.output_end()
        self.assertEqual(self.position(), (2, 44))


if __name__ == "__main__":
    unittest.main()
