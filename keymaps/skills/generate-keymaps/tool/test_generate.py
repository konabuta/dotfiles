"""Regression tests for separate targets and preservation of source notation."""
import json
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

from generate import read_sources

SCRIPT = Path(__file__).with_name("generate.py")
PRD = r"""
## 操作一覧

### Editor

| キー | モード | 場面 | 操作結果 | 定義元（ファイルと行） |
| --- | --- | --- | --- | --- |
| `\\` | Normal | Global | List buffers | `editor.lua:8` |
| `q` | Normal | Oil | Close explorer | `oil.lua:2` |
| `q` | Normal | Preview | Close preview | `preview.lua:5` |
"""


class SourceReferences(unittest.TestCase):
    def test_valid_references(self):
        for cell, expected in [
            ("config.lua:1", "config.lua:1"),
            ("`keys.lua:46-52`", "keys.lua:46-52"),
            ("``a,b.lua:2``、`editor.lua:3-9`", "a,b.lua:2, editor.lua:3-9"),
            ("keys.lua:2, editor.lua:3-9", "keys.lua:2, editor.lua:3-9"),
        ]:
            with self.subTest(cell=cell):
                self.assertEqual(read_sources(cell), expected)

    def test_invalid_references(self):
        for cell in ["keys.lua:0", "keys.lua:8-0", "keys.lua:8-3",
                     "`keys.lua:2`、`editor.lua`", "keys.lua:2,", "`keys.lua:2"]:
            with self.subTest(cell=cell), self.assertRaisesRegex(ValueError, "file:line"):
                read_sources(cell)


class SeparateTargets(unittest.TestCase):
    def test_app_without_pillow(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            prd, app = root / "prd.md", root / "app"
            prd.write_text(PRD.replace("`oil.lua:2`", "`oil.lua:2-4`、`close.lua:8`"))
            command = [sys.executable, "-S", str(SCRIPT), "app", str(prd), str(app)]
            subprocess.run(command, check=True, capture_output=True)
            data = json.loads((app / "src/inventory.json").read_text())
            self.assertEqual([r["key"] for r in data["bindings"]], [r"\\", "q", "q"])
            self.assertEqual([r["context"] for r in data["bindings"]], ["Global", "Oil", "Preview"])
            self.assertEqual(data["bindings"][1]["source"], "oil.lua:2-4, close.lua:8")
            self.assertFalse(list(app.rglob("*.png")))
            self.assertNotEqual(subprocess.run(command, capture_output=True).returncode, 0)

    def test_bad_row_preserves_output(self):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            prd, images = root / "prd.md", root / "images"
            prd.write_text(PRD.replace("oil.lua:2", "unknown"))
            result = subprocess.run([sys.executable, str(SCRIPT), "wallpapers", str(prd), str(images)],
                                    capture_output=True, text=True)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("file:line", result.stderr)
            self.assertFalse(images.exists())


if __name__ == "__main__":
    unittest.main()
