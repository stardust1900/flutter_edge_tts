"""下载并生成本地国旗 PNG 资源, 供 Flutter 语言下拉离线显示。

用法:
    python scripts/download_flags.py
    python scripts/download_flags.py --force

国家码来源:
  1. 与 edge-tts 网站一致的 LANG_FLAG_PREF 覆盖映射
  2. 未命中时从 assets/voices.json 的 locale 末段派生(如 zh-CN -> cn)
"""

from __future__ import annotations

import argparse
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
VOICES = ROOT / "assets" / "voices.json"
FLAGS_DIR = ROOT / "assets" / "flags"

LANG_FLAG_PREF = {
    "en": "us", "es": "es", "fr": "fr", "de": "de", "pt": "br", "ar": "sa",
    "it": "it", "nl": "nl", "ru": "ru", "zh": "cn", "ja": "jp", "ko": "kr",
    "ms": "my", "ta": "in", "ur": "pk", "bn": "bd", "sw": "ke",
    "fil": "ph", "ca": "es", "eu": "es", "gl": "es",
    "yue": "cn", "zh-tw": "cn", "zh-cn": "cn",
}

PRIMARY_URL = "https://flagcdn.com/24x18/{cc}.png"
FALLBACK_URL = "https://flagcdn.com/w20/{cc}.png"
USER_AGENT = "Mozilla/5.0 (Flutter Edge TTS flag asset builder)"


def collect_country_codes() -> set[str]:
    import json

    data = json.loads(VOICES.read_text(encoding="utf-8"))
    codes = set(LANG_FLAG_PREF.values())
    for voice in data.get("voices", []):
        language = str(voice.get("language", "")).lower()
        if language in LANG_FLAG_PREF:
            codes.add(LANG_FLAG_PREF[language])
            continue
        locale = str(voice.get("locale", ""))
        parts = locale.replace("_", "-").split("-")
        candidate = (parts[-1] if parts else language).lower()
        if len(candidate) == 2 and candidate.isalpha():
            codes.add(candidate)
    return {code for code in codes if len(code) == 2 and code.isalpha()}


def download(url: str, destination: Path) -> bool:
    request = urllib.request.Request(url, headers={"User-Agent": USER_AGENT})
    try:
        with urllib.request.urlopen(request, timeout=15) as response:
            payload = response.read()
        if not payload.startswith(b"\x89PNG"):
            return False
        destination.write_bytes(payload)
        return True
    except Exception:
        return False


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--force", action="store_true", help="重新下载已存在的国旗")
    args = parser.parse_args()

    codes = sorted(collect_country_codes())
    FLAGS_DIR.mkdir(parents=True, exist_ok=True)

    downloaded = 0
    skipped = 0
    failed: list[str] = []
    for cc in codes:
        destination = FLAGS_DIR / f"{cc}.png"
        if destination.exists() and not args.force:
            skipped += 1
            continue
        if download(PRIMARY_URL.format(cc=cc), destination) or download(
            FALLBACK_URL.format(cc=cc), destination
        ):
            downloaded += 1
        else:
            failed.append(cc)

    print(f"Flags: {downloaded} downloaded, {skipped} skipped, {len(codes)} total")
    if failed:
        print(f"Failed country codes: {', '.join(failed)}")


if __name__ == "__main__":
    main()
