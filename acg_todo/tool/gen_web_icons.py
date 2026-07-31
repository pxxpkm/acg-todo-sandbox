"""Generate web favicon + PWA icons from a source square image."""
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
SRC = Path(
    r"C:\Users\Leo\.grok\sessions\C%3A%5Ctodo_copy2"
    r"\019facd8-115a-74f2-87f0-ae98b23ea57c\images\1.jpg"
)
WEB = ROOT / "web"
ICONS = WEB / "icons"
CREAM = (246, 241, 232, 255)


def main() -> None:
    ICONS.mkdir(parents=True, exist_ok=True)
    img = Image.open(SRC).convert("RGBA")
    w, h = img.size
    side = min(w, h)
    left = (w - side) // 2
    top = (h - side) // 2
    img = img.crop((left, top, left + side, top + side))

    def solid(size: int) -> Image.Image:
        base = Image.new("RGBA", (size, size), CREAM)
        scaled = img.resize((size, size), Image.Resampling.LANCZOS)
        base.alpha_composite(scaled)
        return base.convert("RGB")

    def maskable(size: int, pad_ratio: float = 0.12) -> Image.Image:
        canvas = Image.new("RGBA", (size, size), CREAM)
        inner = int(size * (1 - 2 * pad_ratio))
        scaled = img.resize((inner, inner), Image.Resampling.LANCZOS)
        off = (size - inner) // 2
        layer = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        layer.paste(scaled, (off, off), scaled)
        canvas.alpha_composite(layer)
        return canvas.convert("RGB")

    solid(32).save(WEB / "favicon.png", format="PNG", optimize=True)
    solid(192).save(ICONS / "Icon-192.png", format="PNG", optimize=True)
    solid(512).save(ICONS / "Icon-512.png", format="PNG", optimize=True)
    maskable(192).save(ICONS / "Icon-maskable-192.png", format="PNG", optimize=True)
    maskable(512).save(ICONS / "Icon-maskable-512.png", format="PNG", optimize=True)
    solid(180).save(ICONS / "apple-touch-icon.png", format="PNG", optimize=True)

    for p in [
        WEB / "favicon.png",
        ICONS / "Icon-192.png",
        ICONS / "Icon-512.png",
        ICONS / "Icon-maskable-192.png",
        ICONS / "Icon-maskable-512.png",
        ICONS / "apple-touch-icon.png",
    ]:
        print(p.relative_to(ROOT), Image.open(p).size, p.stat().st_size)


if __name__ == "__main__":
    main()
