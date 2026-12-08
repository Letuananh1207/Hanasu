// Kiểm quy tắc bộ chuẩn Hanasu (.claude/skills/hanasu-dev). Dart thuần, chạy từ gốc dự án.
//
//   dart tool/check.dart              quét toàn bộ lib/
//   dart tool/check.dart --changed    chỉ file .dart trong lib/ đổi so với HEAD (kể cả file mới chưa track)
//   --summary   chỉ in số đếm theo quy tắc
//   --report    luôn thoát 0
//   --max=N     số chỗ in tối đa mỗi quy tắc (mặc định 20)
//
// Quy tắc (E = lỗi, thoát 1 · W = cảnh báo):
//   E-LAYER     import sai lớp theo bảng phụ thuộc (decisions/0001-kien-truc.md)
//   E-UIIMPORT  gói UI Flutter (material/widgets/cupertino) ngoài tầng UI
//   E-STRUCT    file nằm ngoài cấu trúc thư mục đã chốt
//   W-CROSS     tính năng A import ui/ hoặc logic/ của tính năng B
//   W-COLOR     Color(0x…) ngoài lib/core/theme/app_colors.dart
//   W-FONT      fontSize: bằng số ngoài lib/core/theme/app_text_styles.dart
//   W-STRING    chuỗi tiếng Việt viết thẳng (phải qua l10n)
//   W-LONG      file quá 400 dòng
//   E-BUILDWAIT build() async của notifier / FutureProvider trong features/ chờ thứ không phải kho dữ liệu (R-TN-4:
//               chờ dịch vụ ngoài không được chặn màn). Có lý do thật → ghi `// tn-ok: <lý do>` trên dòng đó hoặc ngay trên.
//
// Bỏ qua file sinh tự động: lib/l10n/gen/, *.g.dart, *.freezed.dart.

import 'dart:convert';
import 'dart:io';

const _rules = <String, String>{
  'E-LAYER': 'import sai lớp (xem decisions/0001-kien-truc.md)',
  'E-UIIMPORT': 'gói UI Flutter ngoài tầng UI',
  'E-STRUCT': 'file nằm ngoài cấu trúc thư mục đã chốt',
  'W-CROSS': 'tính năng import ui/ hoặc logic/ của tính năng khác',
  'W-COLOR': 'Color(0x…) viết cứng — dùng AppColors',
  'W-FONT': 'fontSize viết số — dùng AppTextStyles',
  'W-STRING': 'chuỗi tiếng Việt viết thẳng — dùng AppLocalizations',
  'W-LONG': 'file quá 400 dòng',
  'E-BUILDWAIT': 'build()/FutureProvider chờ thứ không phải kho dữ liệu — chạy nền, cập nhật sau (R-TN-4)',
};

/// Đầu một hàm dựng trạng thái màn hình: `build() async {` của notifier, hoặc thân `FutureProvider…((ref) async {`.
final _buildStart = RegExp(r'(\bbuild\(\)\s*async\s*\{)|(FutureProvider\S*\(\s*\(ref\)\s*async\s*\{)');

/// Được chờ trong build: kho dữ liệu (repository) trên máy.
final _repoAwait = RegExp(r'await\s+\S*(repo|Repo|Repository|repository)');

/// Dòng `await` không hợp lệ trong các hàm dựng (R-TN-4), 0-based.
List<int> buildWaits(List<String> lines) {
  final out = <int>[];
  var depth = 0;
  var inBuild = false;
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (!inBuild && _buildStart.hasMatch(line)) {
      inBuild = true;
      depth = 0;
    }
    if (!inBuild) continue;
    final t = line.trim();
    final code = t.startsWith('//') ? '' : line;
    if (code.contains('await ') &&
        !_repoAwait.hasMatch(code) &&
        !line.contains('tn-ok:') &&
        !(i > 0 && lines[i - 1].contains('tn-ok:'))) {
      out.add(i);
    }
    depth += '{'.allMatches(code).length - '}'.allMatches(code).length;
    if (depth <= 0) inBuild = false;
  }
  return out;
}

const _pkg = 'hanasu';
final _vi = RegExp(r'[À-ỹĐđ]');
final _strLit = RegExp(r'''(['"])((?:\\.|(?!\1).)*)\1''');
final _importRe = RegExp(r'''^\s*(import|export|part)\s+['"]([^'"]+)['"]''');
final _uiPkg = RegExp(r'^package:flutter/(material|widgets|cupertino)\.dart$');

class Hit {
  Hit(this.file, this.line, this.text);
  final String file;
  final int line;
  final String text;
}

/// Lớp của một đường dẫn trong lib/ (không có tiền tố lib/). null = ngoài cấu trúc.
class Layer {
  Layer(this.kind, [this.feature]);
  final String kind; // main · app · l10n · core · core-ui · data · logic · ui
  final String? feature;
}

Layer? classify(String p) {
  if (p == 'main.dart') return Layer('main');
  final s = p.split('/');
  if (s.length < 2) return null;
  switch (s[0]) {
    case 'app':
      return Layer('app');
    case 'l10n':
      return Layer('l10n');
    case 'core':
      return (s.length > 2 && (s[1] == 'theme' || s[1] == 'widgets'))
          ? Layer('core-ui')
          : Layer('core');
    case 'features':
      if (s.length < 4) return null;
      if (!const {'data', 'logic', 'ui'}.contains(s[2])) return null;
      return Layer(s[2], s[1]);
  }
  return null;
}

bool isGenerated(String p) =>
    p.startsWith('lib/l10n/gen/') ||
    p.endsWith('.g.dart') ||
    p.endsWith('.freezed.dart');

/// Trả về mã quy tắc nếu `from` import `to` là vi phạm, null nếu hợp lệ.
String? checkLayer(Layer from, Layer to) {
  final same = from.feature != null && from.feature == to.feature;
  final isFeat = const {'data', 'logic', 'ui'}.contains(to.kind);
  switch (from.kind) {
    case 'main':
    case 'app':
      return to.kind == 'main' ? 'E-LAYER' : null;
    case 'ui':
      if (to.kind == 'app' || to.kind == 'main') return 'E-LAYER';
      if (isFeat && !same && to.kind != 'data') return 'W-CROSS';
      return null;
    case 'logic':
      if (const {'app', 'main', 'l10n', 'core-ui', 'ui'}.contains(to.kind)) {
        return 'E-LAYER';
      }
      if (isFeat && !same && to.kind != 'data') return 'W-CROSS';
      return null;
    case 'data':
      if (const {'app', 'main', 'l10n', 'core-ui', 'ui', 'logic'}
          .contains(to.kind)) {
        return 'E-LAYER';
      }
      return null;
    case 'core':
      if (const {'app', 'main', 'l10n', 'core-ui'}.contains(to.kind) ||
          isFeat) {
        return 'E-LAYER';
      }
      return null;
    case 'core-ui':
      if (const {'app', 'main'}.contains(to.kind) || isFeat) return 'E-LAYER';
      return null;
  }
  return null;
}

String norm(String p) => p.replaceAll('\\', '/');

/// Gộp đường dẫn tương đối `rel` vào thư mục của `file` (cả hai posix, tính từ gốc).
String resolve(String file, String rel) {
  final parts = file.split('/')..removeLast();
  for (final seg in rel.split('/')) {
    if (seg == '..') {
      if (parts.isNotEmpty) parts.removeLast();
    } else if (seg != '.') {
      parts.add(seg);
    }
  }
  return parts.join('/');
}

List<String> gitLines(List<String> args) {
  final r = Process.runSync('git', args,
      runInShell: true, stdoutEncoding: utf8, stderrEncoding: utf8);
  if (r.exitCode != 0) return const [];
  return const LineSplitter()
      .convert(r.stdout as String)
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty)
      .toList();
}

/// File đổi so với HEAD + file mới chưa track. Repo chưa có commit → mọi file.
List<String> changedFiles() {
  final hasHead =
      Process.runSync('git', ['rev-parse', '--verify', '-q', 'HEAD'],
              runInShell: true)
          .exitCode ==
      0;
  final files = <String>{
    ...(hasHead
        ? gitLines(['diff', '--name-only', 'HEAD'])
        : gitLines(['ls-files', '--cached'])),
    ...gitLines(['ls-files', '--others', '--exclude-standard']),
  };
  return files.map(norm).toList();
}

void main(List<String> args) {
  final changed = args.contains('--changed');
  final summary = args.contains('--summary');
  final report = args.contains('--report');
  var max = 20;
  for (final a in args) {
    if (a.startsWith('--max=')) max = int.tryParse(a.substring(6)) ?? 20;
  }

  List<String> files;
  if (changed) {
    files = changedFiles()
        .where((f) => f.startsWith('lib/') && f.endsWith('.dart'))
        .where((f) => File(f).existsSync())
        .toList();
  } else {
    final dir = Directory('lib');
    files = dir.existsSync()
        ? dir
            .listSync(recursive: true)
            .whereType<File>()
            .map((f) => norm(f.path))
            .where((f) => f.endsWith('.dart'))
            .toList()
        : <String>[];
  }
  files = files.where((f) => !isGenerated(f)).toList()..sort();

  final hits = {for (final k in _rules.keys) k: <Hit>[]};

  for (final f in files) {
    final rel = f.substring(4); // bỏ 'lib/'
    final from = classify(rel);
    final lines = File(f).readAsLinesSync();
    if (from == null) hits['E-STRUCT']!.add(Hit(f, 1, rel));
    if (lines.length > 400) {
      hits['W-LONG']!.add(Hit(f, 1, '${lines.length} dòng'));
    }
    if (rel.startsWith('features/')) {
      for (final i in buildWaits(lines)) {
        hits['E-BUILDWAIT']!.add(Hit(f, i + 1, lines[i].trim()));
      }
    }
    final isColors = rel == 'core/theme/app_colors.dart';
    final isText = rel == 'core/theme/app_text_styles.dart';
    final uiAllowed = from == null ||
        const {'main', 'app', 'ui', 'core-ui'}.contains(from.kind);

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      final t = line.trim();
      if (t.startsWith('//') || t.startsWith('*') || t.startsWith('/*')) {
        continue;
      }
      final m = _importRe.firstMatch(line);
      if (m != null) {
        final uri = m.group(2)!;
        if (_uiPkg.hasMatch(uri) && !uiAllowed) {
          hits['E-UIIMPORT']!.add(Hit(f, i + 1, t));
        }
        String? target;
        if (uri.startsWith('package:$_pkg/')) {
          target = uri.substring('package:$_pkg/'.length);
        } else if (!uri.contains(':')) {
          final abs = resolve(f, uri);
          if (abs.startsWith('lib/')) target = abs.substring(4);
        }
        if (target != null && from != null) {
          final to = classify(target);
          if (to != null) {
            final code = checkLayer(from, to);
            if (code != null) hits[code]!.add(Hit(f, i + 1, t));
          }
        }
        continue;
      }
      if (!isColors && line.contains('Color(0x')) {
        hits['W-COLOR']!.add(Hit(f, i + 1, t));
      }
      if (!isText && RegExp(r'fontSize:\s*\d').hasMatch(line)) {
        hits['W-FONT']!.add(Hit(f, i + 1, t));
      }
      for (final s in _strLit.allMatches(line)) {
        if (_vi.hasMatch(s.group(2)!)) {
          hits['W-STRING']!.add(Hit(f, i + 1, t));
          break;
        }
      }
    }
  }

  var errors = 0;
  final out = StringBuffer();
  for (final e in hits.entries) {
    if (e.value.isEmpty) continue;
    if (e.key.startsWith('E-')) errors += e.value.length;
    if (summary) {
      out.writeln('${e.key.padRight(11)} ${e.value.length}');
      continue;
    }
    out.writeln('${e.key}  ${_rules[e.key]} (${e.value.length})');
    for (final h in e.value.take(max)) {
      final text = h.text.length > 100 ? '${h.text.substring(0, 100)}…' : h.text;
      out.writeln('  ${h.file}:${h.line}  $text');
    }
    if (e.value.length > max) out.writeln('  … còn ${e.value.length - max}');
  }
  if (out.isNotEmpty) stdout.write(out);
  if (errors > 0 && !report) exit(1);
}
