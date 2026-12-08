"""Đo trải nghiệm trên máy thật (quy tắc R-TN trong docs/testing/quy_tac.md) bằng bản Hanasu Demo.

    python tool/device_check.py              đo trên bản demo đã cài
    python tool/device_check.py --build      build + cài bản demo (release) rồi đo
    python tool/device_check.py --reset      xoá dữ liệu demo trước khi đo (gỡ + cài lại bản apk vừa build)
    python tool/device_check.py --build --mic   build bản dùng micro + nhận giọng thật (mặc định: giọng nói giả,
                                                không micro, không loa — lib/app/demo/scripted_speech.dart)
    --runs N    số vòng (mặc định 5) · --serial S   chọn máy khi cắm nhiều máy

Mỗi vòng: Trang chủ → bấm "Bắt đầu" → giữ mic 1 giây không nói → thả → chờ "Chưa nghe rõ" → nút Back.
App (bản demo) tự ghi mốc `HNPERF <khoá> <ms> frames <tổng> <chậm>` ra logcat (lib/app/demo/perf_log.dart); script
đọc lại, lấy số **lớn nhất** của mỗi khoá so với ngưỡng. Không đạt → thoát 1.

Ngưỡng (người dùng chốt 2026-12-08, mức "Chuẩn"):
    R-TN-1  hold    giữ mic → "Đang nghe…" hiện          ≤ 100 ms
    R-TN-2  open    bấm Bắt đầu → đề + mic hiện          ≤ 300 ms
    R-TN-5  mic     giữ mic → micro mở xong              ≤ 300 ms
    R-TN-6  result  thả mic → kết quả / "Chưa nghe rõ"   ≤ 1000 ms
    R-TN-7  frames  khung dựng + vẽ quá 16 ms            ≤ 5 %
"""

import argparse
import os
import re
import subprocess
import sys
import time

PACKAGE = 'com.hanasu.app.demo'
START_LABEL = 'Bắt đầu'
MIC_LABEL = 'Giữ để nói'

LIMITS = [  # (mã, khoá, ngưỡng ms, mô tả)
    ('R-TN-1', 'hold', 100, 'giữ mic → "Đang nghe…"'),
    ('R-TN-2', 'open', 300, 'bấm Bắt đầu → đề + mic'),
    ('R-TN-5', 'mic', 300, 'giữ mic → micro mở xong'),
    ('R-TN-6', 'result', 1000, 'thả mic → kết quả'),
]
SLOW_FRAMES = ('R-TN-7', 5.0)  # % khung quá 16 ms

ADB = ['adb']


def adb(*args, check=True):
    r = subprocess.run(ADB + list(args), capture_output=True)
    if check and r.returncode != 0:
        sys.exit(f'adb {" ".join(args)} lỗi: {r.stderr.decode("utf-8", "replace").strip()}')
    return r.stdout.decode('utf-8', 'replace')


def find(label, tries=4):
    """Tâm phần tử có nhãn (content-desc) đúng [label] trên màn hiện tại; nhiều phần tử → lấy cái lớn nhất.

    Thử lại vài lần: máy vừa cài lại app vẽ khung đầu chậm hơn."""
    for i in range(tries):
        found = _find_once(label)
        if found:
            return found
        time.sleep(1.5)
    sys.exit(f'Không thấy "{label}" trên màn hình. Bản demo còn từ để nói không? (thử --reset)')


def _find_once(label):
    adb('shell', 'uiautomator', 'dump', '/sdcard/hanasu_ui.xml')
    xml = adb('shell', 'cat', '/sdcard/hanasu_ui.xml')
    best = None
    for m in re.finditer(r'content-desc="([^"]*)"[^>]*bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', xml):
        if m.group(1) != label:
            continue
        x1, y1, x2, y2 = map(int, m.groups()[1:])
        area = (x2 - x1) * (y2 - y1)
        if best is None or area > best[0]:
            best = (area, (x1 + x2) // 2, (y1 + y2) // 2)
    return (best[1], best[2]) if best else None


def launch():
    adb('shell', 'am', 'force-stop', PACKAGE)
    adb('shell', 'monkey', '-p', PACKAGE, '-c', 'android.intent.category.LAUNCHER', '1')
    time.sleep(5)  # mở app + đồng bộ dữ liệu demo + kiểm sẵn nhận giọng


def main():
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    ap = argparse.ArgumentParser()
    ap.add_argument('--build', action='store_true')
    ap.add_argument('--reset', action='store_true')
    ap.add_argument('--mic', action='store_true')
    ap.add_argument('--runs', type=int, default=5)
    ap.add_argument('--serial')
    a = ap.parse_args()
    if a.serial:
        ADB.extend(['-s', a.serial])

    devices = [l for l in adb('devices').splitlines()[1:] if l.strip().endswith('device')]
    if not devices:
        sys.exit('Không thấy máy nào qua adb (cắm máy, bật gỡ lỗi USB).')

    if a.build:
        fake = '' if a.mic else ' --dart-define=HANASU_FAKE_STT=true'
        subprocess.run(f'flutter build apk --release --dart-define=HANASU_DEMO=true{fake}', shell=True, check=True)
        adb('install', '-r', 'build/app/outputs/flutter-apk/app-release.apk')
    if PACKAGE not in adb('shell', 'pm', 'list', 'packages', PACKAGE):
        sys.exit('Chưa cài Hanasu Demo — chạy lại với --build.')
    if a.reset:
        # Gỡ rồi cài lại: một số máy (ColorOS) chặn `pm clear` qua adb. Lần giữ mic đầu sẽ hỏi lại quyền micro.
        apk = 'build/app/outputs/flutter-apk/app-release.apk'
        if not os.path.exists(apk):
            sys.exit('Chưa có file apk — chạy với --build --reset.')
        adb('uninstall', PACKAGE)
        adb('install', apk)
    adb('shell', 'pm', 'grant', PACKAGE, 'android.permission.RECORD_AUDIO', check=False)

    launch()
    start = find(START_LABEL)
    adb('logcat', '-c')
    mic = None
    for i in range(a.runs):
        adb('shell', 'input', 'tap', str(start[0]), str(start[1]))
        time.sleep(1.5)
        if mic is None:
            mic = find(MIC_LABEL)
        adb('shell', 'input', 'motionevent', 'DOWN', str(mic[0]), str(mic[1]))
        time.sleep(1.0)
        adb('shell', 'input', 'motionevent', 'UP', str(mic[0]), str(mic[1]))
        time.sleep(4.0)  # "Chưa nghe rõ" hiện 3 giây
        adb('shell', 'input', 'keyevent', '4')
        time.sleep(1.5)
        print(f'vòng {i + 1}/{a.runs} xong')

    log = adb('logcat', '-d')
    samples = {}
    frames = []
    for m in re.finditer(r'HNPERF (\w+) (\d+) frames (\d+) (\d+)', log):
        samples.setdefault(m.group(1), []).append(int(m.group(2)))
        frames.append((int(m.group(3)), int(m.group(4))))

    failed = False
    print(f'\n{"Mã":8} {"Đo":34} {"lớn nhất":>9} {"giữa":>6} {"ngưỡng":>8}  kết quả')
    for code, key, limit, desc in LIMITS:
        vals = sorted(samples.get(key, []))
        if not vals:
            print(f'{code:8} {desc:34} {"—":>9} {"—":>6} {limit:>6}ms  KHÔNG CÓ SỐ ĐO')
            if key == 'mic' and 'no selected voice recognition service' in log:
                print('         → máy chưa chọn dịch vụ nhận giọng nói (Cài đặt → nhập bằng giọng nói); micro không thu')
            failed = True
            continue
        worst, mid = vals[-1], vals[len(vals) // 2]
        ok = worst <= limit
        failed |= not ok
        print(f'{code:8} {desc:34} {worst:>7}ms {mid:>4}ms {limit:>6}ms  {"đạt" if ok else "KHÔNG ĐẠT"} ({len(vals)} lần)')
    code, limit = SLOW_FRAMES
    if len(frames) >= 2 and frames[-1][0] > frames[0][0]:
        total = frames[-1][0] - frames[0][0]
        slow = frames[-1][1] - frames[0][1]
        pct = 100.0 * slow / total
        ok = pct <= limit
        failed |= not ok
        print(f'{code:8} {"khung quá 16 ms":34} {pct:>8.1f}% {"":>6} {limit:>7.0f}%  '
              f'{"đạt" if ok else "KHÔNG ĐẠT"} ({slow}/{total} khung)')
    else:
        print(f'{code:8} {"khung quá 16 ms":34} không đủ số đo  KHÔNG ĐẠT')
        failed = True
    sys.exit(1 if failed else 0)


if __name__ == '__main__':
    main()
