import unittest
from pathlib import Path
from tempfile import TemporaryDirectory
from validate_registry import SOURCE, source_index, source_link_ok, structure_ok, work_ids

def card(n):
    return "\n".join(f"## {i:02d}. Section" for i in range(1, n + 1))

class StructureTests(unittest.TestCase):
    def test_small(self):
        self.assertTrue(structure_ok("FR-063", "S", card(5)))
        self.assertFalse(structure_ok("FR-063", "S", card(15)))

    def test_legacy(self):
        self.assertTrue(structure_ok("FR-039", "S", card(15)))

    def test_full(self):
        for level in ("M", "L"):
            self.assertTrue(structure_ok("FR-063", level, card(15)))
            self.assertFalse(structure_ok("FR-063", level, card(5)))

    def test_invalid(self):
        self.assertFalse(structure_ok("FR-063", "", card(5)))
        self.assertFalse(structure_ok("FR-063", "S", card(5).replace("03.", "02.")))

    def test_ranges(self):
        self.assertEqual(work_ids("W001–W003, W005"), {1, 2, 3, 5})

class SourceLinkTests(unittest.TestCase):
    path = "docs/02-task-statement/card.md"

    def test_links(self):
        sources = {"W001": self.path, "W002": self.path, "W003": "docs/02-task-statement/other.md"}
        url = SOURCE + self.path + "#w001"
        self.assertTrue(source_link_ok("W001", url, sources))
        self.assertTrue(source_link_ok("W001–W002", url, sources))
        self.assertFalse(source_link_ok("W001–W003", url, sources))
        self.assertFalse(source_link_ok("W001–W004", url, sources))
        self.assertFalse(source_link_ok("W002", url, sources))
        self.assertFalse(source_link_ok("W001", url.replace("#w001", "#L1"), sources))
        self.assertFalse(source_link_ok("W001", url.replace("/main/", "/old-commit/"), sources))

    def test_relative_links(self):
        origin = "docs/03-functional-requirements/03.02-requirements-register/03.02.01-fr-001.md"
        sources = {"W001": self.path}
        self.assertTrue(source_link_ok("W001", "../../02-task-statement/card.md#w001", sources, origin))
        self.assertFalse(source_link_ok("W001", SOURCE + self.path + "#w001", sources, origin))
        self.assertFalse(source_link_ok("W001", "../../02-task-statement/card.md#w002", sources, origin))

    def test_retired_ids(self):
        with TemporaryDirectory() as temp:
            root = Path(temp)
            path = root / self.path
            path.parent.mkdir(parents=True)
            for w in ("W554", "W566"):
                path.write_text(f'- **{w}.** <a name="{w.lower()}"></a>Work\n', encoding="utf-8")
                self.assertTrue(any(f"retired work identifier {w}" in e for e in source_index(root)[1]))

    def test_anchor_index(self):
        with TemporaryDirectory() as temp:
            root = Path(temp)
            path = root / self.path
            path.parent.mkdir(parents=True)
            path.write_text('- **W001.** <a name="w001"></a>Work\n', encoding="utf-8")
            sources, errors = source_index(root)
            self.assertEqual(sources, {"W001": self.path})
            self.assertEqual(errors, [])
            # Moving the line cannot invalidate the stable anchor.
            path.write_text('\n\n' + path.read_text(encoding="utf-8"), encoding="utf-8")
            self.assertEqual(source_index(root), (sources, []))
            path.write_text('- **W001.** Work\n', encoding="utf-8")
            self.assertTrue(source_index(root)[1])
            path.write_text('- **W001.** <a name="w002"></a>Work\n', encoding="utf-8")
            self.assertTrue(source_index(root)[1])
            path.write_text('- **W001.** <a name="w001"></a>Work\n' * 2, encoding="utf-8")
            self.assertTrue(source_index(root)[1])

if __name__ == "__main__":
    unittest.main()
