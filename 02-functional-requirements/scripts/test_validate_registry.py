import unittest
from validate_registry import structure_ok, work_ids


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


if __name__ == "__main__":
    unittest.main()
