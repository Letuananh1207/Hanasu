"""Đọc từ của bản Hanasu Demo từ dữ liệu giả `assets/demo/hanasu_mock.json` — dùng chung cho device_speak / gen_test_audio.

Mỗi từ: {id, target, reading, meaning} như app thấy sau khi ghép trường (bỏ HTML, furigana; Nghĩa chỉ dòng đầu).
Note thiếu Từ hoặc Nghĩa bị bỏ (không vào app, R-VAO-5).
"""

import json
import re

MOCK = 'assets/demo/hanasu_mock.json'


def _plain(html):
    text = re.sub(r'<\s*br\s*/?\s*>|<\s*/?\s*(div|p|li)\b[^>]*>', '\n', html or '', flags=re.I)
    text = re.sub(r'<[^>]*>|\[sound:[^\]]*\]', '', text).replace('&nbsp;', ' ')
    lines = [re.sub(r'\s+', ' ', l).strip() for l in text.split('\n')]
    return '\n'.join(l for l in lines if l)


def _target(html):
    return re.sub(r'\s+', '', re.sub(r'\[[^\]]*\]', '', _plain(html)))


def _furigana(html):
    text = _plain(html)
    if '[' not in text:
        return ''
    return re.sub(r'\s+', '', re.sub(r'[\u3400-\u9fff\uf900-\ufaff々〆ヶ]+\[([^\]]*)\]', r'\1', text))


def load_notes():
    with open(MOCK, encoding='utf-8') as f:
        mock = json.load(f)
    fmap = mock['settings']['fieldMap']
    app = {c['ankiNoteId']: c for c in mock['appCards']}
    out = []
    for n in mock['ankiNotes']:
        m = fmap.get(n['model'])
        if not m:
            continue
        f = n['fields']
        target = _target(f.get(m['target'], ''))
        meaning = _plain(f.get(m['meaning'], '')).split('\n')[0]
        if not target or not meaning:
            continue
        reading = (_target(f.get(m.get('reading', ''), '')) or _furigana(f.get(m['target'], ''))
                   or app.get(n['noteId'], {}).get('reading') or target)
        situations = _plain(f.get(m['situations'], '')) if m.get('situations') else ''
        out.append({'id': n['noteId'], 'target': target, 'reading': reading, 'meaning': meaning,
                    'situations': [l for l in situations.splitlines() if l]})
    return out
