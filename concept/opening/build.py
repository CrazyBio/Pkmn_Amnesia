"""Puts the fonts into src.html and writes index.html, one file that opens in any browser."""
import base64
from pathlib import Path

here = Path(__file__).parent
page = (here / "src.html").read_text(encoding="utf-8")
for weight in ("400", "700"):
    font = (here / "fonts" / f"grenze-latin-{weight}-normal.woff2").read_bytes()
    page = page.replace(f"@F{weight}@", base64.b64encode(font).decode())
(here / "index.html").write_text(page, encoding="utf-8")
print("Wrote", here / "index.html")
