"""Build a fresh Waku project and wallpapers from a keymaps PRD."""
import argparse
import json
import re
import shutil
from pathlib import Path
from tempfile import TemporaryDirectory

HERE = Path(__file__).resolve().parent
COLUMNS = ["キー", "モード", "場面", "操作結果", "定義元（ファイルと行）"]
# A quoted path can contain the same comma used to separate source locations.
SOURCE_ITEM = re.compile(
    r"(?:(?P<fence>`+)(?P<quoted>[^`]+)(?P=fence)|(?P<bare>[^`、,]+))"
    r"\s*(?P<separator>[、,]|$)"
)


def read_sources(cell):
    locations = []
    while cell:
        item = SOURCE_ITEM.match(cell)
        if not item:
            break
        location = (item["quoted"] or item["bare"]).strip()
        lines = re.fullmatch(r".+:([1-9]\d*)(?:-([1-9]\d*))?", location)
        if not lines or (lines[2] and int(lines[2]) < int(lines[1])):
            break
        locations.append(location)
        if not item["separator"]:
            return ", ".join(locations)
        cell = cell[item.end():].lstrip()
    raise ValueError("expected file:line or file:start-end for each source")


def read_bindings(prd):
    records = []
    section = None
    group = None
    in_table = False
    for number, line in enumerate(prd.read_text().splitlines(), 1):
        line = line.strip()
        if line.startswith("## "):
            section = line[3:]
            group = None
            in_table = False
        if section != "操作一覧":
            continue
        if line.startswith("### "):
            group = line[4:].strip()
            in_table = False
        if not line.startswith("|"):
            if in_table and line:
                raise ValueError(f"{prd}:{number}: unexpected text inside the operation table")
            if not line:
                in_table = False
            continue
        cells = [v.strip() for v in re.split(r"(?<!\\)\|", line.strip("|"))]
        if cells == COLUMNS:
            in_table = True
            continue
        if not in_table or len(cells) != 5:
            raise ValueError(f"{prd}:{number}: expected the five operation columns")
        if all(re.fullmatch(r":?-{3,}:?", v) for v in cells):
            continue
        key, mode, context, action = [
            re.sub(r"^(`+)(.*)\1$", r"\2", v).replace(r"\|", "|") for v in cells[:4]
        ]
        if not all([key, mode, context, action]):
            raise ValueError(f"{prd}:{number}: incomplete binding")
        try:
            source = read_sources(cells[4].replace(r"\|", "|"))
        except ValueError as error:
            raise ValueError(f"{prd}:{number}: {error}") from None
        records.append(dict(group=group or context, key=key, mode=mode,
                            context=context, action=action, source=source))
    if not records:
        raise ValueError(f"{prd}: empty operation inventory")
    return records


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("target", choices=["app", "wallpapers", "all"])
    parser.add_argument("prd", type=Path)
    parser.add_argument("output", type=Path, help="a new output directory")
    parser.add_argument("--leader", help="leader label confirmed from this PRD")
    parser.add_argument("--font", help="path to a monospace TrueType font")
    parser.add_argument("--retina", nargs=2, type=int, default=(3024, 1964), metavar=("WIDTH", "HEIGHT"))
    parser.add_argument("--ultrawide", nargs=2, type=int, default=(5986, 2506), metavar=("WIDTH", "HEIGHT"))
    args = parser.parse_args()
    if args.output.exists():
        parser.error(f"output already exists: {args.output}")
    if any(min(size) < 1 for size in [args.retina, args.ultrawide]):
        parser.error("image dimensions must be positive")
    records = read_bindings(args.prd)
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with TemporaryDirectory(dir=args.output.parent) as directory:
        work = Path(directory) / "result"
        work.mkdir()
        variants = []
        for label, (width, height) in [("Retina", args.retina), ("Ultrawide", args.ultrawide)]:
            for theme in ("light", "dark"):
                filename = f"neovim-keymap-{label.lower()}-{theme}.png"
                variants.append(dict(label=label, theme=theme, width=width, height=height,
                                     url=f"/wallpapers/{filename}"))
        if args.target in ("app", "all"):
            shutil.copytree(HERE / "app", work, dirs_exist_ok=True)
            payload = dict(leader=args.leader, bindings=records, wallpapers=variants)
            (work / "src" / "inventory.json").write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n")
        if args.target in ("wallpapers", "all"):
            from wallpaper import render
            pictures = work if args.target == "wallpapers" else work / "public" / "wallpapers"
            pictures.mkdir(parents=True, exist_ok=True)
            for item in variants:
                render(records, (item["width"], item["height"]), item["theme"], args.font,
                       args.leader, pictures / Path(item["url"]).name)
        # Never replace an existing run, even an empty directory, during publication.
        args.output.mkdir()
        try:
            work.replace(args.output)
        except OSError:
            args.output.rmdir()
            raise
    print(f"{args.output}: {args.target} generated from {len(records)} bindings")


if __name__ == "__main__":
    main()
