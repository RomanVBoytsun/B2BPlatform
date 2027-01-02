#!/usr/bin/env python3
"""Regression tests for the structural validator; intentionally broken disposable trees."""
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

VALIDATOR = Path(__file__).with_name("validate.py")

class StructuralValidationTests(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.root = Path(self.tmp.name)
        tool = self.root / "tools/documentation/validate.py"
        tool.parent.mkdir(parents=True)
        shutil.copyfile(VALIDATOR, tool)
        shutil.copyfile(VALIDATOR.with_name("run_checks.py"), tool.with_name("run_checks.py"))
        self.write("README.md", "# B2B-платформа\n")
        self.write("docs/README.md", "# Проектная документация\n\n[← На главную](../README.md)\n\nДокументация охватывает предметную модель проекта.\n\n- [01. Модель](01-model/README.md)\n")
        self.write("docs/01-model/README.md", "# 01. Модель\n\n[← Проектная документация](../README.md)\n\nРаздел описывает предметную модель и её границы.\n\n- [01.01. Карточка](01.01-card.md)\n")
        self.card = "docs/01-model/01.01-card.md"
        self.original = "# 01.01. Карточка\n\n[← 01. Модель](README.md)\n\n## 01.01.01. Решение\n\n<a name=\"w001\"></a>\n## Повтор\n## Повтор\n"
        self.write(self.card, self.original)
        self.write("project-management/README.md", "# Управление проектом\n\n[← На главную](../README.md)\n")
        self.workflow = ".github/workflows/documentation-validation.yml"
        self.write(self.workflow, 'on:\n  push:\n    branches: [main]\n  pull_request:\n    branches: [main]\njobs:\n  validate:\n    steps:\n      - uses: actions/checkout@v4\n        with:\n          fetch-depth: 0\n      - run: python tools/documentation/run_checks.py offline\n  technical-sql-regressions:\n    steps:\n      - uses: actions/checkout@v4\n        with:\n          fetch-depth: 0\n      - run: python tools/documentation/run_checks.py sql\n')
        self.write("docs/01-model/images/diagram.mmd", "flowchart LR\nA --> B\n")
        self.write("docs/01-model/images/diagram.svg", "<svg/>\n")

    def write(self, name, text):
        path = self.root / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text, encoding="utf-8")

    def run_validator(self, *expected):
        result = subprocess.run([sys.executable, str(self.root / "tools/documentation/validate.py")],
                                cwd=self.root, capture_output=True, text=True)
        if expected:
            self.assertNotEqual(result.returncode, 0, result.stdout)
            for message in expected:
                self.assertIn(message, result.stdout)
        else:
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)

    def append(self, text):
        self.write(self.card, self.original + "\n" + text + "\n")

    def test_valid_tree_and_anchors(self):
        self.append("[01.01. Карточка](#w001) [01.01.01. Решение](#010101-решение) [Повтор](#повтор-1)\n"
                    "[Ссылка][target]\n\n[target]: #w001\n"
                    "```md\n[Example](missing.md#bad)\n```")
        self.run_validator()

    def test_local_group_anchor_and_html_links(self):
        self.append('[01. Группа](#group-01)\n\n<a name="group-01"></a>\n\n## 01. Группа\n'
                    '<img src="images/diagram.svg" alt="Схема" />')
        self.run_validator()

    def test_missing_html_link_and_reference_number(self):
        self.append('<a href="#not-present">Нет</a>\n'
                    '[раздел 02 «Карточка»][doc]\n\n[doc]: #w001')
        self.run_validator("Missing anchor", "Cross-reference number mismatch")

    def test_wrong_reference_number_and_missing_anchors(self):
        self.append("[06.01. Карточка](#w001) [Неверно](#absent) [Другой документ](README.md#missing)")
        self.run_validator("Cross-reference number mismatch", "Missing anchor", "#absent", "README.md#missing")

    def test_missing_target_and_removed_control_material(self):
        self.append("[Нет](unavailable.md)\nТребуется `.migration/prototype-model.md`.")
        self.run_validator("Missing link target", "Missing control material")

    def test_absolute_repo_links(self):
        self.append("[Текущий](https://github.com/RomanVBoytsun/B2BPlatform/blob/main/README.md) "
                    "[Устаревший](https://raw.githubusercontent.com/RomanVBoytsun/B2BPlatform_new/main/README.md)")
        self.run_validator("Internal link must be relative", "B2BPlatform_new")

    def test_missing_script_paths(self):
        self.write("docs/01-model/scripts/check.py", 'from pathlib import Path\nROOT = Path(__file__).resolve().parents[2]\nold = ROOT / "06-technical-specification/sql"\nlocal = Path(__file__).with_name("missing.sql")\nlocal.read_text()\n')
        self.write("docs/01-model/scripts/bundle.psql", "\\ir missing.sql\n")
        self.run_validator("Missing script path", "Missing script input", "Missing SQL include")

    def test_embedded_diagram(self):
        self.append("```mermaid\nflowchart LR\nA --> B\n```")
        self.run_validator("Embedded diagram must be stored as source and rendering")

    def test_graphic_locations_and_source_pairs(self):
        (self.root / "docs/01-model/images/diagram.svg").unlink()
        self.write("docs/01-model/diagram.puml", "@startuml\n@enduml")
        self.run_validator("Graphic outside images/", "Diagram source has no same-name rendering")

    def test_readme_only_toc_and_missing_child(self):
        self.write("docs/01-model/README.md",
                   "# 01. Модель\n\n[← Проектная документация](../README.md)\n")
        self.run_validator("README has no substantive domain content", "README lacks direct child link")

    def test_non_russian_heading_and_source_html(self):
        self.write(self.card, self.original.replace("Карточка", "Card", 1))
        self.write("docs/01-model/scripts/prototype.html", "<html></html>")
        self.run_validator("Document heading must be in Russian", "Source HTML must be outside docs/")

    def test_missing_inventory_validator_in_ci(self):
        content = (self.root / self.workflow).read_text()
        self.write(self.workflow, content.replace("python tools/documentation/run_checks.py offline", "echo skipped"))
        self.run_validator("Mandatory CI runner missing or bypassable: validate")

    def test_pr_filter_independent_of_push(self):
        content = (self.root / self.workflow).read_text()
        self.write(self.workflow, content.replace("pull_request:\n    branches: [main]", "pull_request:\n    branches: [not-main]"))
        self.run_validator("CI pull_request must independently cover all changes to main")

    def test_duplicate_active_graphic_and_bad_svg(self):
        self.write("docs/01-model/images/diagram-copy.mmd", "flowchart LR\n  A --> B\n")
        self.write("docs/01-model/images/diagram-copy.svg", "not SVG")
        self.run_validator("Duplicate active Mermaid source", "Malformed SVG")

    def test_duplicated_rule_and_index_and_stale_reference(self):
        rule = "Правило должно быть единственным источником истины для всех связанных документов. " * 3
        self.write("docs/07-technical-specification/07.02-services/07.02.01-service.md", rule)
        self.write("docs/07-technical-specification/07.03-data-and-storage/07.03.01-data.md",
                   rule + "\n\n```sql\nCREATE INDEX ix ON app.t (id);\n```\n")
        self.write("docs/07-technical-specification/07.03-data-and-storage/scripts/baseline/test.sql",
                   "CREATE INDEX ix ON app.t (id);")
        self.append("Technical contract validation, [Q-011](../../project-management/open-questions.md#q-011)")
        self.run_validator("Duplicate technical rule", "Duplicate executable SQL index", "Obsolete workflow reference", "Closed Q-011 must reference the confirmed contract basis in 10.04")

    def test_ci_absent(self):
        (self.root / self.workflow).unlink()
        self.run_validator("Missing CI", "Missing required documentation validation workflow")

    def test_ci_not_automatic_or_missing_validator(self):
        self.write(self.workflow, "on:\n  workflow_dispatch:\njobs: {}\n")
        self.run_validator("CI push must independently cover all changes to main", "Invalid workflow")

if __name__ == "__main__":
    unittest.main()
