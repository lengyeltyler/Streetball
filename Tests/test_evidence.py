"""Fast checks on negative cases for offline reports. No engine needed."""
import json
import tempfile
import unittest
from pathlib import Path
from drive_review import inspect
from validate_season import validate

class Evidence(unittest.TestCase):
    def setUp(self):
        self.data=[]
        for i, label in enumerate(("center","outside","quick-hook","quick-post","alternate")):
            team=[0,1,0,1,1][i]
            for drive in range(12):
                snap=[team,55000,drive,0,1,10.,0.,1.15,2.,2.,4.,"TACKLE   /   ON DOWNS"]
                self.data.append("SNAP "+json.dumps(snap))
            self.data.append("DRIVES "+json.dumps([team,12,0,12,12,12,label]))
        self.data.append("Failures 0")

    def review(self):
        with tempfile.TemporaryDirectory() as directory:
            path=Path(directory)/"test.log"
            path.write_text("\n".join(self.data))
            return inspect(path)

    def test_complete(self):
        self.assertEqual(len(self.review()),5)

    def test_missing_drive(self):
        del self.data[3]
        with self.assertRaisesRegex(ValueError,"invalid drive report"):
            self.review()

    def test_missing_end(self):
        self.data.pop()
        with self.assertRaisesRegex(ValueError,"incomplete"):
            self.review()

    def test_wrong_score(self):
        self.data[0]=self.data[0].replace("TACKLE","TOUCHDOWN")
        with self.assertRaisesRegex(ValueError,"invalid drive report"):
            self.review()

    def test_seed_collision(self):
        with self.assertRaisesRegex(ValueError,"Wrong or reused"):
            validate([dict(game=0,seed=899)],900,1)

    def test_truncated_season(self):
        with self.assertRaisesRegex(ValueError,"Missing game"):
            validate([dict(game=0,seed=900)],900,2)

if __name__=="__main__":
    unittest.main()
