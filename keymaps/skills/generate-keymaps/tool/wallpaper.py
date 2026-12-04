"""Typeset the full binding inventory into equal-width reading columns."""
import math
import textwrap

from PIL import Image, ImageDraw, ImageFont


def load_font(path, size):
    for candidate in ([path] if path else ["/System/Library/Fonts/Menlo.ttc", "DejaVuSansMono.ttf"]):
        try:
            return ImageFont.truetype(candidate, size)
        except OSError:
            continue
    raise ValueError("Supply a readable monospace TTF or TTC with --font")


def render(records, size, theme, font_path, leader, destination):
    width, height = size
    if min(size) < 96:
        raise ValueError(f"{size}: canvas is too small for readable text")
    dark = theme == "dark"
    background, ink, accent, line = (
        ("#101c21", "#ecf5ef", "#82dcc2", "#33464a") if dark else
        ("#f5f2e9", "#152c31", "#126956", "#ccd6ca")
    )
    image = Image.new("RGB", size, background)
    draw = ImageDraw.Draw(image)
    margin = width // 36
    top = height // 8
    draw.text((margin, top // 3), "Neovim / Keymaps", fill=ink, font=load_font(font_path, top // 3), anchor="lt")
    if leader:
        draw.text((width-margin, top // 2), f"Leader = {leader}", fill=accent,
                  font=load_font(font_path, top // 7), anchor="rt")
    columns = 3 if width / height < 2 else 4
    gutter = margin // 2
    col_width = (width - 2 * margin - (columns - 1) * gutter) // columns
    for point in range(max(14, height // 62), 13, -1):
        font = load_font(font_path, point)
        step = math.ceil(point * 1.4)
        capacity = max(1, int(col_width / font.getlength("M")))
        layout = []
        col, y = 0, top
        for row in records:
            scope = row["mode"] if row["context"] == "Global" else f'{row["mode"]} / {row["context"]}'
            lines = [(text, accent) for text in textwrap.wrap(f'{row["key"]}   {scope}', capacity)]
            lines += [(text, ink) for text in textwrap.wrap(row["action"], capacity)]
            block = step * len(lines) + point
            if y + block > height - margin:
                col, y = col + 1, top
            if col >= columns or y + block > height - margin:
                break
            x = margin + col * (col_width + gutter)
            if any(font.getlength(t) > col_width for t, _ in lines):
                break
            layout.append((x, y, lines))
            y += block
        else:
            for x, y, lines in layout:
                draw.line((x, y - point // 3, x + col_width, y - point // 3), fill=line)
                for text, color in lines:
                    draw.text((x, y), text, font=font, fill=color, anchor="lt")
                    y += step
            image.save(destination)
            return
    raise ValueError(f"{size}: inventory does not fit; review the layout near {row['source']}")
