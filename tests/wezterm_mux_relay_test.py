"""python3 -m unittest tests/wezterm_mux_relay_test.py"""
import socket, subprocess, sys, tempfile, threading, unittest
from pathlib import Path

RELAY = Path(__file__).parent.parent / "common/wezterm/.local/bin/wezterm-mux-relay"
BIG = 5_000_000  # far more than any socket or pipe buffer


class Relay(unittest.TestCase):
    def setUp(self):
        d = tempfile.TemporaryDirectory(dir="/tmp")  # a unix socket path is limited to 104 bytes
        self.addCleanup(d.cleanup)
        listener = socket.socket(socket.AF_UNIX)
        self.addCleanup(listener.close)
        listener.bind(d.name + "/s")
        listener.listen()
        listener.settimeout(10)
        self.p = subprocess.Popen([sys.executable, str(RELAY), d.name + "/s"], bufsize=0,
                                  stdin=subprocess.PIPE, stdout=subprocess.PIPE)
        self.addCleanup(self.p.stdout.close)
        self.addCleanup(self.p.stdin.close)
        self.addCleanup(self.p.wait)
        self.addCleanup(self.p.kill)
        self.server, _ = listener.accept()
        self.addCleanup(self.server.close)
        self.server.settimeout(10)

    def read_exactly(self, read, n):
        got = 0
        while got < n:
            data = read(65536)
            self.assertTrue(data, f"closed after {got} bytes")
            got += len(data)

    def test_both_sides_write_everything_before_reading(self):
        def window():
            view = memoryview(b"w" * BIG)
            while view:
                view = view[self.p.stdin.write(view):]

        t = threading.Thread(target=window, daemon=True)
        t.start()
        self.server.sendall(b"s" * BIG)  # times out if the relay stops reading
        t.join(10)
        self.assertFalse(t.is_alive(), "the window is blocked writing")
        self.read_exactly(self.server.recv, BIG)
        self.read_exactly(self.p.stdout.read, BIG)

    def test_exits_when_the_window_closes(self):
        self.p.stdin.close()
        self.assertEqual(self.p.wait(5), 0)

    def test_exits_when_the_server_stops(self):
        self.server.close()
        self.assertEqual(self.p.wait(5), 0)


if __name__ == "__main__":
    unittest.main()
