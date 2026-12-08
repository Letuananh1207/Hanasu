"""Thử chấm điểm trên máy thật mà không cần người nói. Mặc định **im lặng**: bản Hanasu Demo build với
`HANASU_FAKE_STT` lấy câu "nói" từ file script đẩy vào qua adb (lib/app/demo/scripted_speech.dart) — không dùng
micro, không phát âm mẫu ra loa.

    python tool/device_speak.py --build           build + cài bản demo giọng nói giả (một lần)
    python tool/device_speak.py                   mỗi thẻ đang hiện: "nói" đúng từ đích → mong đợi Đạt
    python tool/device_speak.py --kind doc        nói bằng cách đọc (kana) → Đạt
    python tool/device_speak.py --kind sai        nói từ của thẻ khác → không Đạt
    python tool/device_speak.py --kind im_lang    không nói gì → "Chưa nghe rõ"
    python tool/device_speak.py --say 諦めました --say はい      câu tuỳ ý, lần lượt mỗi lần thả mic
    --cards N   số lần thử (mặc định 3) · --serial S
    --loa       (có tiếng!) dùng micro + nhận giọng thật, phát file của tool/gen_test_audio.py từ loa máy tính

Dòng đặc biệt cho --say: `!micDenied`, `!micBlocked` (lỗi lúc giữ mic), `!sttMissing` (lỗi lúc thả) → khay lỗi.
Thẻ Đạt đổi tầng trong dữ liệu demo; làm lại từ đầu: `python tool/device_check.py --reset`.
"""

import argparse
import json
import os
import re
import subprocess
import sys
import tempfile
import time

from demo_notes import load_notes

PACKAGE = 'com.hanasu.app.demo'
SAY_PATH = '/sdcard/Android/data/com.hanasu.app.demo/files/say.txt'  # = ScriptedSpeechRecognizer.defaultPath
AUDIO = 'test_assets/audio'
ADB = ['adb']

RESULT = {  # sự kiện `result` → kết quả (PracticePhase / SpeechFault trong lib/)
    'passed': 'dat',
    'waiting': 'noi_tiep',  # tầng 2–3 nói sai khi còn giờ → chờ nói tiếp (R-CHAM-7)
    'notHeard': 'chua_nghe_ro',
    'micDenied': 'khay_loi',
    'micBlocked': 'khay_loi',
    'sttMissing': 'khay_loi',
}


def adb(*args):
    return subprocess.run(ADB + list(args), capture_output=True).stdout.decode('utf-8', 'replace')


def labels():
    """(nhãn, tâm, diện tích) của mọi phần tử có content-desc trên màn hiện tại."""
    adb('shell', 'uiautomator', 'dump', '/sdcard/hanasu_ui.xml')
    xml = adb('shell', 'cat', '/sdcard/hanasu_ui.xml')
    out = []
    for m in re.finditer(r'content-desc="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml):
        x1, y1, x2, y2 = map(int, m.groups()[1:])
        out.append((m.group(1), ((x1 + x2) // 2, (y1 + y2) // 2), (x2 - x1) * (y2 - y1)))
    return out


def center(items, label):
    hits = sorted([i for i in items if i[0] == label], key=lambda i: -i[2])
    return hits[0][1] if hits else None


def push_say(text):
    """Đặt câu sẽ "nói" ở lần thả mic kế tiếp (chế độ giả)."""
    with tempfile.NamedTemporaryFile('w', encoding='utf-8', suffix='.txt', delete=False) as f:
        f.write(text + '\n')
        local = f.name
    try:
        # Thư mục do app tạo lúc mở (thư mục adb tạo thì app không đọc được).
        out = subprocess.run(ADB + ['push', local, SAY_PATH], capture_output=True)
        if out.returncode != 0:
            sys.exit('Không đẩy được câu vào app — mở Hanasu Demo (bản --build) một lần rồi chạy lại.')
    finally:
        os.remove(local)


def main():
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    ap = argparse.ArgumentParser()
    ap.add_argument('--kind', default='tu', choices=['tu', 'doc', 'sai', 'im_lang'])
    ap.add_argument('--say', action='append')
    ap.add_argument('--cards', type=int, default=3)
    ap.add_argument('--build', action='store_true')
    ap.add_argument('--loa', action='store_true')
    ap.add_argument('--serial')
    a = ap.parse_args()
    if a.serial:
        ADB.extend(['-s', a.serial])

    if a.build:
        fake = '' if a.loa else ' --dart-define=HANASU_FAKE_STT=true'
        subprocess.run(f'flutter build apk --release --dart-define=HANASU_DEMO=true{fake}', shell=True, check=True)
        print(adb('install', '-r', 'build/app/outputs/flutter-apk/app-release.apk').strip())
        adb('shell', 'am', 'force-stop', PACKAGE)
        adb('shell', 'monkey', '-p', PACKAGE, '-c', 'android.intent.category.LAUNCHER', '1')
        time.sleep(5)

    notes = load_notes()
    index = {n['id']: i for i, n in enumerate(notes)}

    def plan(note_id):
        """(câu nói, file âm thanh, mong đợi) cho thẻ [note_id]."""
        if a.kind == 'im_lang':
            return '', 'im_lang.wav', 'chua_nghe_ro'
        i = index[note_id]
        n = notes[i]
        if a.kind == 'sai':
            return notes[(i + 1) % len(notes)]['target'], f'{n["id"]}_sai.wav', 'khong_dat'
        word = n['target' if a.kind == 'tu' else 'reading']
        if not n['situations']:
            # Tầng 3 không có tình huống cần một câu có thêm từ nội dung (R-CHAM-14) — câu này đạt ở mọi tầng.
            word = f'いい{word}がある'
        return word, f'{n["id"]}_{a.kind}.wav', 'dat'

    if a.loa:
        import winsound
        if not os.path.exists(os.path.join(AUDIO, 'manifest.json')):
            stop('Chưa có file âm thanh — chạy python tool/gen_test_audio.py')

    # Sự kiện bản demo ghi ra logcat (lib/app/demo/perf_log.dart): `HNEVENT card <id>|done`, `HNEVENT result <...>`.
    def events():
        return re.findall(r'HNEVENT (\w+) (\S+)', adb('logcat', '-d', '-s', 'flutter'))

    def wait_event(names, seen_before, timeout=5.0):
        until = time.time() + timeout
        while time.time() < until:
            ev = events()
            new = [d for n, d in ev[seen_before:] if n in names]
            if new:
                return new[-1], len(ev)
            time.sleep(0.1)
        return None, seen_before

    def stop(msg):
        print(msg)
        sys.exit(1)

    # Luôn vào Luyện từ Trang chủ để có sự kiện `card` của thẻ đầu.
    start = center(labels(), 'Bắt đầu')
    for _ in range(3):  # đang ở Luyện / khay lỗi đang mở → Back về Trang chủ
        if start is not None:
            break
        adb('shell', 'input', 'keyevent', '4')
        time.sleep(1.0)
        start = center(labels(), 'Bắt đầu')
    if start is None:
        stop('Không thấy nút "Bắt đầu" — mở Hanasu Demo (bản --build) ở Trang chủ rồi chạy lại.')
    adb('logcat', '-c')
    adb('shell', 'input', 'tap', str(start[0]), str(start[1]))
    card, pos = wait_event(('card',), 0)
    if card is None:
        stop('Không thấy thẻ nào sau khi bấm Bắt đầu.')
    mic = center(labels(), 'Giữ để nói')
    if mic is None:
        stop('Không thấy mic "Giữ để nói" trên màn Luyện.')

    says = list(a.say or [])
    rows = []
    after_fail = False
    for k in range(len(says) if says else a.cards):
        if card == 'done':
            print('Hết thẻ trong phiên.')
            break
        if says:
            text, wav, expect = says[k], None, '?'
        else:
            text, wav, expect = plan(int(card))
        if not a.loa:
            push_say(text)
        if after_fail:
            # Màn trượt / nhắc lại đặt mic chỗ khác → tìm lại (không tìm mỗi lượt: chậm 1–2 s, tầng 2 chỉ có 3 s).
            mic = center(labels(), 'Giữ để nói') or mic
        adb('shell', 'input', 'motionevent', 'DOWN', str(mic[0]), str(mic[1]))
        if a.loa:
            time.sleep(0.4)
            winsound.PlaySound(os.path.join(AUDIO, wav), winsound.SND_FILENAME)
        time.sleep(0.4)
        adb('shell', 'input', 'motionevent', 'UP', str(mic[0]), str(mic[1]))
        result, pos = wait_event(('result', 'fault'), pos)
        seen = RESULT.get(result, 'khong_dat') if result else 'khong_co_ket_qua'
        note = ''
        if a.loa and 'no selected voice recognition service' in adb('logcat', '-d'):
            note = '(máy chưa chọn dịch vụ nhận giọng nói)'
        after_fail = (result or '').startswith('fail')
        ok = expect in ('?', seen) or (expect == 'khong_dat' and seen == 'noi_tiep')
        rows.append(ok)
        print(f'thẻ {card}  "{text}"  mong đợi {expect:12} thấy {seen:12} ({result})  {"ĐÚNG" if ok else "SAI"} {note}')
        if result == 'waiting':
            time.sleep(10.0)  # tầng 2–3: chờ hết giờ (≤ 8 s) → trượt + phát mẫu xong → chờ nhắc lại
        if result == 'passed' or (result or '').startswith('fail'):
            nxt, pos2 = wait_event(('card',), pos, timeout=8.0)
            if nxt is not None:
                card, pos = nxt, pos2

    print()
    print(f'{sum(rows)}/{len(rows)} đúng mong đợi')
    sys.exit(0 if rows and all(rows) else 1)

if __name__ == '__main__':
    main()
