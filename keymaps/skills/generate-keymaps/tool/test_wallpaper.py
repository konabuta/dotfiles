"""Layout regressions for dense inventories and mixed-width text."""
import io
import unittest
from unittest.mock import patch

try:
    from PIL import Image, ImageDraw
except ModuleNotFoundError:
    Image = None


@unittest.skipIf(Image is None, "wallpaper generation requires Pillow")
class WallpaperLayout(unittest.TestCase):
    def test_cjk_run_wraps_within_column(self):
        from wallpaper import wrap_text

        class Font:
            def getlength(self, text):
                return sum(1 if char.isascii() else 2 for char in text)

        font = Font()
        text = "Open プレビューを表示する"
        lines = wrap_text(text, font, 8)
        self.assertEqual("".join(lines), text.replace(" ", ""))
        self.assertTrue(all(font.getlength(line) <= 8 for line in lines))

    def test_dense_inventory_renders_every_row(self):
        from wallpaper import render

        rows = [dict(key=str(i), mode="Normal", context="Global", action="Open", source="nvim.lua:8")
                for i in range(48)]
        image = io.BytesIO()
        image.name = "wallpaper.png"
        with patch.object(ImageDraw.ImageDraw, "line", autospec=True) as rule:
            render(rows, (960, 960), "light", None, None, image)
        self.assertEqual(rule.call_count, len(rows))
        with Image.open(image) as result:
            self.assertEqual(result.size, (960, 960))


if __name__ == "__main__":
    unittest.main()
