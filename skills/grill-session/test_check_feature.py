"""Exercise the documented pilot and common discovery mistakes."""

import tempfile
import unittest
from pathlib import Path

from check_feature import validate


class GrillFeatureTest(unittest.TestCase):
    def setUp(self):
        guide = Path(__file__).with_name("pilot.md").read_text(encoding="utf-8")
        self.sample = guide.split("```gherkin\n")[1].split("```")[0]

    def check(self, text):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / "pilot.feature"
            path.write_text(text, encoding="utf-8")
            return validate(path)

    def test_pilot(self):
        self.assertEqual(self.check(self.sample), [])
        self.assertEqual(self.check(self.sample.replace("a page author", "an editor")), [])

    def test_discovery_gaps(self):
        for text, message in [
            (self.sample.replace("in order to", "to"), "expected As a"),
            (self.sample.split("Example:")[0], "needs an Example"),
            (self.sample.replace("Rule:", "# Rule:"), "orphan"),
            (self.sample.replace("Example:", "Scenario:"), "use 'Example'"),
            (self.sample.replace("Then ", "And "), "missing then"),
        ]:
            with self.subTest(message=message):
                self.assertIn(message, " ".join(self.check(text)))


if __name__ == "__main__":
    unittest.main()
