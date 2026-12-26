"""Integrity checks for the log reviewer. Does not run a benchmark."""
import json
import unittest

from pace_review import inspect

class Review(unittest.TestCase):
    def setUp(self):
        self.rows = {
            "DEVICE": {"display":"macOS", "cap":0, "vsync":1, "viewport":"(1920.0, 1080.0)"},
            "STARTUP": {"engine_to_first_post_draw_ms":500},
            "SESSION": {"viewport_changes":0},
            "WINDOWS": {"pre_to_post_draw":[12000,1,2,4,8], "measured":[12000,12,15,21,52]},
            "MEMORY": [[0,1000,1,1,0]],
            "RESULT": [["normal","exact","150"],12000,80,12,15,21,52,{"live":1},100,1000,1200,30],
            "OUTLIER": {"startup":False, "from":"live"},
        }

    def issues(self):
        return inspect([key+" "+json.dumps(value) for key, value in self.rows.items()])[0]

    def test_intact(self):
        self.assertEqual(self.issues(), [])

    def test_silent_stall_loss(self):
        self.rows.pop("OUTLIER")
        self.assertIn("stall inventory mismatch", self.issues())

    def test_no_headless(self):
        self.rows["DEVICE"]["display"] = "headless"
        self.assertIn("missing rendered frame evidence", self.issues())

    def test_sync_mismatch(self):
        self.rows["DEVICE"]["vsync"] = 0
        self.assertIn("sync or frame limit mismatch", self.issues())

    def test_changed_viewport(self):
        self.rows["SESSION"]["viewport_changes"] = 1
        self.assertIn("viewport changed or was not exact 1080p", self.issues())

if __name__ == "__main__":
    unittest.main()
