#!/usr/bin/env python3
"""Make the website publish the Japanese docs (docs/ja) of this repository.

The website (touying-typ.github.io) maps docs/en and docs/zh in its
scripts/copy-docs.py and lists the locales 'en' and 'zh' in its
docusaurus.config.js. This script runs in CI right after `npm run copy-docs`,
with the website checkout as the working directory, and adds Japanese the same
way the website will one day do itself:

  * touying/docs/ja is copied to i18n/ja/docusaurus-plugin-content-docs/current
  * docusaurus.config.js gets the locale, its dropdown label, the search
    language and the "edit this page" link target

Once the website configures 'ja' on its own, the script does nothing. Until
then, every text it replaces must be found exactly once. A website that changed
shape fails the step, because a silent no-op would publish the docs without
Japanese and nobody would notice.

Usage (from the website checkout):
    python3 touying/.github/scripts/enable-ja-locale.py
"""

import pathlib
import shutil
import sys

CONFIG = pathlib.Path("docusaurus.config.js")
SOURCE = pathlib.Path("touying/docs/ja")
TARGET = pathlib.Path("i18n/ja/docusaurus-plugin-content-docs/current")

# (old text, new text), each old text must occur exactly once in the config.
REPLACEMENTS = [
    (
        "locales: ['en', 'zh'],",
        "locales: ['en', 'zh', 'ja'],",
    ),
    (
        "zh: { label: '中文' },",
        "zh: { label: '中文' },\n      ja: { label: '日本語' },",
    ),
    (
        "{ languages: ['en', 'zh'] }",
        "{ languages: ['en', 'zh', 'ja'] }",
    ),
    (
        "const lang = locale === 'zh' ? 'zh' : 'en';",
        "const lang = ['zh', 'ja'].includes(locale) ? locale : 'en';",
    ),
]


def locales_line(text: str) -> str:
    """Return the `locales: [...]` line of the config, or exit if there is none."""
    lines = [line for line in text.splitlines() if line.strip().startswith("locales:")]
    if len(lines) != 1:
        sys.exit(f"{CONFIG}: expected exactly one 'locales:' line, found {len(lines)}")
    return lines[0]


def main() -> None:
    if not CONFIG.is_file():
        sys.exit(f"{CONFIG} not found, run this in the website checkout")
    text = CONFIG.read_text(encoding="utf-8")

    if "'ja'" in locales_line(text) or '"ja"' in locales_line(text):
        print("The website already configures the locale ja, nothing to do.")
        return

    if not SOURCE.is_dir():
        sys.exit(f"{SOURCE} not found, this version of touying has no Japanese docs")

    for old, new in REPLACEMENTS:
        count = text.count(old)
        if count != 1:
            sys.exit(
                f"{CONFIG}: expected the text below exactly once, found {count}x.\n"
                f"The website changed, update {pathlib.Path(__file__).name}.\n"
                f"  {old}"
            )
        text = text.replace(old, new)

    # Everything is checked before the first write, so a failure leaves the
    # checkout as copy-docs made it.
    CONFIG.write_text(text, encoding="utf-8")
    shutil.copytree(SOURCE, TARGET, dirs_exist_ok=True)
    files = sum(1 for path in TARGET.rglob("*") if path.is_file())
    print(f"Enabled the locale ja: patched {CONFIG}, copied {files} files to {TARGET}.")


if __name__ == "__main__":
    main()
