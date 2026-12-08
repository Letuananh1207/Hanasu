"""Tạo file âm thanh tiếng Nhật để thử nhận giọng / chấm điểm khi phát triển — không cần người nói.

    python tool/gen_test_audio.py            tạo vào test_assets/audio/ (bỏ qua file đã có)
    python tool/gen_test_audio.py --force    tạo lại hết
    --voice "Microsoft Haruka Desktop"       giọng Windows (offline, không gửi gì ra ngoài)

Nguồn từ: assets/demo/hanasu_mock.json (dữ liệu giả của bản Hanasu Demo, đọc qua tool/demo_notes.py). Mỗi thẻ 3 file, cùng 1 file im lặng:
    <id>_tu.wav    đọc từ đích (mặt chữ)            → mong đợi: đạt
    <id>_doc.wav   đọc cách đọc (kana)              → mong đợi: đạt
    <id>_sai.wav   đọc từ đích của thẻ khác         → mong đợi: không đạt
    im_lang.wav    2 giây im lặng                   → mong đợi: "Chưa nghe rõ"
Danh sách + kết quả mong đợi: test_assets/audio/manifest.json (đọc bởi tool/device_speak.py).
Âm thanh: WAV 16 kHz, mono, 16 bit. Thư mục test_assets/audio/ không đưa vào git — tạo lại bằng lệnh này.
"""

import argparse
import json
import os
import subprocess
import sys
import tempfile

from demo_notes import load_notes

OUT = 'test_assets/audio'

# PowerShell đọc danh sách (JSON UTF-8) rồi ghi từng file bằng System.Speech (giọng Windows cài sẵn).
PS = r'''
Add-Type -AssemblyName System.Speech
$items = Get-Content -Raw -Encoding UTF8 $args[0] | ConvertFrom-Json
$s = New-Object System.Speech.Synthesis.SpeechSynthesizer
$s.SelectVoice($args[1])
$s.Rate = -1
$fmt = New-Object System.Speech.AudioFormat.SpeechAudioFormatInfo(16000, [System.Speech.AudioFormat.AudioBitsPerSample]::Sixteen, [System.Speech.AudioFormat.AudioChannel]::Mono)
foreach ($it in $items) {
  $s.SetOutputToWaveFile($it.path, $fmt)
  $s.Speak($it.text)
  $s.SetOutputToNull()
}
$s.Dispose()
'''


def main():
    if hasattr(sys.stdout, 'reconfigure'):
        sys.stdout.reconfigure(encoding='utf-8')
    ap = argparse.ArgumentParser()
    ap.add_argument('--force', action='store_true')
    ap.add_argument('--voice', default='Microsoft Haruka Desktop')
    a = ap.parse_args()

    notes = load_notes()
    os.makedirs(OUT, exist_ok=True)

    clips = []  # mục trong manifest
    todo = []  # file cần đọc
    for i, n in enumerate(notes):
        other = notes[(i + 1) % len(notes)]
        for kind, text, expect in [
            ('tu', n['target'], 'dat'),
            ('doc', n['reading'], 'dat'),
            ('sai', other['target'], 'khong_dat'),
        ]:
            name = f'{n["id"]}_{kind}.wav'
            path = os.path.abspath(os.path.join(OUT, name))
            clips.append({'file': name, 'noteId': n['id'], 'target': n['target'], 'meaning': n['meaning'],
                          'text': text, 'expect': expect})
            if a.force or not os.path.exists(path):
                todo.append({'path': path, 'text': text})

    silence = os.path.join(OUT, 'im_lang.wav')
    if a.force or not os.path.exists(silence):
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 'lavfi', '-i', 'anullsrc=r=16000:cl=mono',
                        '-t', '2', '-sample_fmt', 's16', silence], check=True)
    clips.append({'file': 'im_lang.wav', 'noteId': None, 'target': None, 'meaning': None, 'text': '',
                  'expect': 'chua_nghe_ro'})

    if todo:
        with tempfile.TemporaryDirectory() as tmp:
            lst = os.path.join(tmp, 'items.json')
            ps1 = os.path.join(tmp, 'speak.ps1')
            with open(lst, 'w', encoding='utf-8') as f:
                json.dump(todo, f, ensure_ascii=False)
            with open(ps1, 'w', encoding='utf-8-sig') as f:
                f.write(PS)
            subprocess.run(['powershell', '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', ps1, lst, a.voice],
                           check=True)

    with open(os.path.join(OUT, 'manifest.json'), 'w', encoding='utf-8') as f:
        json.dump({'voice': a.voice, 'clips': clips}, f, ensure_ascii=False, indent=1)
    print(f'{len(todo)} file mới · {len(clips)} file trong {OUT}/manifest.json')


if __name__ == '__main__':
    main()
