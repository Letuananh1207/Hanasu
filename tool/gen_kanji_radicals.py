"""Sinh assets/data/kanji_radicals.json từ KANJIDIC2 (EDRDG, CC BY-SA 4.0).

Mỗi chữ kanji → bộ thủ Khang Hy (rad_value rad_type="classical"), viết bằng chữ CJK thường (NFKC của khối
Kangxi Radicals, vd. ⾔ U+2F94 → 言 U+8A00). Dùng cho gợi ý mức 2 (R-CHAM-6).

Chạy lại khi cần cập nhật:
    curl -o kanjidic2.xml.gz http://www.edrdg.org/kanjidic/kanjidic2.xml.gz
    python -I tool/gen_kanji_radicals.py kanjidic2.xml.gz
"""

import gzip
import json
import sys
import unicodedata
import xml.etree.ElementTree as ET
from pathlib import Path

OUT = Path(__file__).resolve().parent.parent / 'assets' / 'data' / 'kanji_radicals.json'


def radical_char(number: int) -> str:
    return unicodedata.normalize('NFKC', chr(0x2F00 + number - 1))


def main(src: str) -> None:
    table: dict[str, str] = {}
    version = ''
    with gzip.open(src, 'rb') as f:
        for _, el in ET.iterparse(f, events=('end',)):
            if el.tag == 'database_version':
                version = el.text or ''
            if el.tag != 'character':
                continue
            literal = el.findtext('literal')
            rad = el.find("radical/rad_value[@rad_type='classical']")
            if literal and rad is not None and rad.text:
                table[literal] = radical_char(int(rad.text))
            el.clear()
    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(
        json.dumps(
            {'source': f'KANJIDIC2 {version} (EDRDG, CC BY-SA 4.0)', 'radicals': table},
            ensure_ascii=False,
            separators=(',', ':'),
        ),
        encoding='utf-8',
    )
    print(f'{len(table)} kanji -> {OUT} ({OUT.stat().st_size} bytes), version {version}')


if __name__ == '__main__':
    main(sys.argv[1])
