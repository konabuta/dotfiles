"""Typeset the full binding inventory into equal-width reading columns."""
import math

from PIL import Image, ImageDraw, ImageFont


def load_font(path, size):
    for candidate in ([path] if path else ["/System/Library/Fonts/Menlo.ttc", "DejaVuSansMono.ttf"]):
        try:
            return ImageFont.truetype(candidate, size)
        except OSError:
            continue
    raise ValueError("Supply a readable monospace TTF or TTC with --font")


def wrap_text(text, font, width):
    """Wrap at spaces when possible and split long words or CJK runs by pixel width."""
    lines = []
    while font.getlength(text) > width:
        low, high = 1, len(text)
        while low < high:
            middle = (low + high + 1) // 2
            if font.getlength(text[:middle]) <= width:
                low = middle
            else:
                high = middle - 1
        space = text.rfind(" ", 0, low + 1)
        end = space if space > 0 else low
        lines.append(text[:end].rstrip())
        text = text[end:].lstrip()
    if text:
        lines.append(text)
    return lines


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
        blocks = []
        for row in records:
            scope = row["mode"] if row["context"] == "Global" else f'{row["mode"]} / {row["context"]}'
            lines = [(text, accent) for text in wrap_text(f'{row["key"]}   {scope}', font, col_width)]
            lines += [(text, ink) for text in wrap_text(row["action"], font, col_width)]
            blocks.append(lines)
        for gap in (point, max(6, point // 2)):
            layout = []
            col, y = 0, top
            for lines in blocks:
                block = step * len(lines) + gap
                if y + block > height - margin:
                    col, y = col + 1, top
                if col >= columns or y + block > height - margin:
                    break
                if any(font.getlength(text) > col_width for text, _ in lines):
                    break
                x = margin + col * (col_width + gutter)
                layout.append((x, y, lines))
                y += block
            if len(layout) == len(blocks):
                break
        if len(layout) == len(blocks):
            for x, y, lines in layout:
                draw.line((x, y - point // 3, x + col_width, y - point // 3), fill=line)
                for text, color in lines:
                    draw.text((x, y), text, font=font, fill=color, anchor="lt")
                    y += step
            image.save(destination)
            return
    raise ValueError(f"{size}: inventory does not fit; review the layout near {records[len(layout)]['source']}")
