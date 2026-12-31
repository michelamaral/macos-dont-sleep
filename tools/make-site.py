#!/usr/bin/env python3
import html
import json
import shutil
import struct
from pathlib import Path
from string import Template

ROOT = Path(__file__).resolve().parent.parent
SITE = ROOT / "site"
DOCS = ROOT / "docs"
BASE = "https://michelamaral.github.io/macos-dont-sleep/"
REPO = "https://github.com/michelamaral/macos-dont-sleep"
TO_PORTUGUESE = (
    "if (/^pt/i.test(navigator.language) && !document.referrer.startsWith(location.origin + location.pathname)) "
    "location.replace('pt-BR/' + location.hash)"
)
PAGES = {
    "en": {"path": "", "root": "", "other_path": "pt-BR/", "shot": "settings.png", "card": "card.png", "redirect": TO_PORTUGUESE},
    "pt-BR": {"path": "pt-BR/", "root": "../", "other_path": "../", "shot": "settings.pt-BR.png", "card": "card.pt-BR.png", "redirect": ""},
}


def png_height(path):
    return struct.unpack(">I", path.read_bytes()[20:24])[0]


def main():
    template = Template((SITE / "template.html").read_text())
    texts = json.loads((SITE / "text.json").read_text())
    for language, page in PAGES.items():
        folder = DOCS / page["path"]
        folder.mkdir(parents=True, exist_ok=True)
        shot = ROOT / "Resources" / page["shot"]
        shutil.copy(shot, DOCS / page["shot"])
        text = {key: html.escape(value) for key, value in texts[language].items()}
        values = {**text, **page, "base": BASE, "repo": REPO, "download": REPO + "/releases/latest/download/Dont-Sleep.dmg", "shot_height": png_height(shot)}
        (folder / "index.html").write_text(template.substitute(values))
    for name in ("style.css", "page.js", "card.png", "card.pt-BR.png"):
        if (SITE / name).exists():
            shutil.copy(SITE / name, DOCS / name)
    shutil.copy(ROOT / "Resources" / "icon.png", DOCS / "icon.png")
    (DOCS / ".nojekyll").touch()
    print("Site written to docs/")


main()
