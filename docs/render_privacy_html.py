#!/usr/bin/env python3
"""Render docs/privacy-policy.md to the publishable privacy-policy.html.

The markdown file is the single source of truth; this script keeps the hosted
copy in sync. It intentionally supports only the constructs the policy uses
(headings, bullet lists, bold, inline code, bare URLs) so the output stays
predictable and dependency-free.

Usage: python3 docs/render_privacy_html.py [output-path]
"""

import html
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
SOURCE = HERE / "privacy-policy.md"
DEFAULT_OUTPUT = HERE / "privacy-policy.html"

PAGE = """<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<style>
  body {{ max-width: 46rem; margin: 2rem auto; padding: 0 1rem;
         font: 16px/1.6 system-ui, -apple-system, "Segoe UI", sans-serif;
         color: #1c1b1f; }}
  h1 {{ font-size: 1.7rem; border-bottom: 1px solid #ddd; padding-bottom: .4rem; }}
  h2 {{ font-size: 1.2rem; margin-top: 2rem; }}
  li {{ margin: .25rem 0; }}
  code {{ background: #f2f2f2; padding: 0 .25rem; border-radius: 4px; }}
  a {{ color: #0b57d0; }}
  @media (prefers-color-scheme: dark) {{
    body {{ background: #121212; color: #e6e1e5; }}
    code {{ background: #2a2a2a; }}
    a {{ color: #9ecaff; }}
    h1 {{ border-color: #333; }}
  }}
</style>
</head>
<body>
{body}
</body>
</html>
"""

URL_RE = re.compile(r"(https?://[^\s<)]+)")


def inline(text: str) -> str:
    out = html.escape(text, quote=False)
    out = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", out)
    out = re.sub(r"`(.+?)`", r"<code>\1</code>", out)
    out = URL_RE.sub(r'<a href="\1">\1</a>', out)
    return out


def render(markdown: str) -> str:
    lines = markdown.splitlines()
    blocks = []
    paragraph: list[str] = []
    item: list[str] | None = None
    items: list[str] = []
    in_comment = False

    def flush_paragraph() -> None:
        if paragraph:
            blocks.append("<p>" + inline(" ".join(paragraph)) + "</p>")
            paragraph.clear()

    def flush_list() -> None:
        nonlocal item
        if item is not None:
            items.append(inline(" ".join(item)))
            item = None
        if items:
            blocks.append("<ul>\n" + "\n".join(f"  <li>{i}</li>" for i in items) + "\n</ul>")
            items.clear()

    def flush() -> None:
        flush_paragraph()
        flush_list()

    for raw in lines:
        line = raw.rstrip()
        if in_comment:
            if "-->" in line:
                in_comment = False
            continue
        if line.lstrip().startswith("<!--"):
            flush()
            if "-->" not in line:
                in_comment = True
            continue
        if not line:
            flush()
            continue
        if line.startswith("# "):
            flush()
            blocks.append(f"<h1>{inline(line[2:])}</h1>")
        elif line.startswith("## "):
            flush()
            blocks.append(f"<h2>{inline(line[3:])}</h2>")
        elif line.startswith("- "):
            flush_paragraph()
            if item is not None:
                items.append(inline(" ".join(item)))
            item = [line[2:]]
        elif item is not None and line.startswith("  "):
            item.append(line.strip())
        else:
            if item is not None:
                # A non-indented line after a list ends the list.
                flush_list()
            paragraph.append(line)
    flush()
    return "\n".join(blocks)


def main() -> None:
    output = Path(sys.argv[1]) if len(sys.argv) > 1 else DEFAULT_OUTPUT
    markdown = SOURCE.read_text(encoding="utf-8")
    title = next(
        (l[2:].strip() for l in markdown.splitlines() if l.startswith("# ")),
        "Privacy Policy",
    )
    page = PAGE.format(title=html.escape(title), body=render(markdown))
    output.write_text(page, encoding="utf-8")
    print(f"wrote {output}")


if __name__ == "__main__":
    main()
