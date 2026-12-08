// Truy vết quy tắc nghiệp vụ ↔ test. Dart thuần, chạy từ gốc dự án.
//
//   dart tool/rule_trace.dart       tóm tắt; quy tắc ok/tk chưa có test → "THIẾU TEST" + thoát 1
//   dart tool/rule_trace.dart -v    thêm số test của từng mã
//
// Sổ: docs/testing/quy_tac.md — dòng bảng `| R-… | Quy tắc | Ví dụ | App |`, trạng thái = chữ đầu ô cuối
// (ok · sửa · tk · máy). Test: mã R-[A-Z]+-\d+ trong mọi *_test.dart ở test/, integration_test/. Quy tắc `máy` (chỉ đo
// được trên máy thật) phải có mã trong tool/device_check.py.

import 'dart:io';

const _book = 'docs/testing/quy_tac.md';
const _device = 'tool/device_check.py';
final _code = RegExp(r'R-[A-Z]+-\d+');
final _row = RegExp(r'^\|\s*(R-[A-Z]+-\d+)\s*\|');

void main(List<String> args) {
  final verbose = args.contains('-v');
  final book = File(_book);
  if (!book.existsSync()) {
    stderr.writeln('Không thấy $_book');
    exit(2);
  }

  final status = <String, String>{}; // mã → ok | sửa | tk | ?
  var fenced = false; // bỏ qua bảng mẫu trong khối ```
  for (final line in book.readAsLinesSync()) {
    if (line.trimLeft().startsWith('```')) fenced = !fenced;
    if (fenced) continue;
    final m = _row.firstMatch(line);
    if (m == null) continue;
    final cells = line.split('|').map((c) => c.trim()).where((c) => c.isNotEmpty).toList();
    final last = cells.isEmpty ? '' : cells.last.toLowerCase();
    final st = last.startsWith('ok')
        ? 'ok'
        : last.startsWith('sửa')
            ? 'sửa'
            : last.startsWith('tk')
                ? 'tk'
                : last.startsWith('máy')
                    ? 'máy'
                    : '?';
    status[m.group(1)!] = st;
  }

  final counts = <String, int>{};
  for (final dir in ['test', 'integration_test']) {
    final d = Directory(dir);
    if (!d.existsSync()) continue;
    for (final f in d.listSync(recursive: true).whereType<File>()) {
      if (!f.path.endsWith('_test.dart')) continue;
      for (final m in _code.allMatches(f.readAsStringSync())) {
        counts[m.group(0)!] = (counts[m.group(0)!] ?? 0) + 1;
      }
    }
  }

  final device = File(_device).existsSync()
      ? _code.allMatches(File(_device).readAsStringSync()).map((m) => m.group(0)!).toSet()
      : <String>{};

  int n(String s) => status.values.where((v) => v == s).length;
  final needTest = status.entries.where((e) => e.value == 'ok' || e.value == 'tk');
  final covered = needTest.where((e) => (counts[e.key] ?? 0) > 0).length;
  stdout.writeln('Quy tắc: ${status.length} · ok ${n('ok')} · sửa ${n('sửa')} · tk ${n('tk')} · máy ${n('máy')}'
      '${n('?') > 0 ? ' · không rõ ${n('?')}' : ''} · ok/tk có test $covered/${needTest.length}');

  final fixing = status.entries.where((e) => e.value == 'sửa').map((e) => e.key).toList();
  if (fixing.isNotEmpty) stdout.writeln('Chờ sửa code: ${fixing.join(', ')}');
  final unknownSt = status.entries.where((e) => e.value == '?').map((e) => e.key).toList();
  if (unknownSt.isNotEmpty) stdout.writeln('Cột App không rõ trạng thái: ${unknownSt.join(', ')}');
  final orphan = counts.keys.where((k) => !status.containsKey(k)).toList()..sort();
  if (orphan.isNotEmpty) stdout.writeln('Mã trong test nhưng không có trong sổ: ${orphan.join(', ')}');

  if (verbose) {
    for (final k in status.keys) {
      stdout.writeln('  $k  ${status[k]}  ${counts[k] ?? 0} test');
    }
  }

  final missing = needTest.where((e) => (counts[e.key] ?? 0) == 0).map((e) => e.key).toList();
  final unmeasured = status.entries
      .where((e) => e.value == 'máy' && !device.contains(e.key))
      .map((e) => e.key)
      .toList();
  if (missing.isNotEmpty) stdout.writeln('THIẾU TEST: ${missing.join(', ')}');
  if (unmeasured.isNotEmpty) stdout.writeln('THIẾU ĐO TRÊN MÁY ($_device): ${unmeasured.join(', ')}');
  if (missing.isNotEmpty || unmeasured.isNotEmpty) exit(1);
}
