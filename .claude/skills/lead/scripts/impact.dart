// Dò ảnh hưởng: file nào dùng (trực tiếp/gián tiếp) các file khớp từ khoá. Dart thuần.
//
//   dart .claude/skills/lead/scripts/impact.dart <từ khoá|đoạn đường dẫn>... [--depth N]
//
// Điểm khởi đầu = file .dart trong lib/, test/ có đường dẫn chứa từ khoá (không phân biệt hoa thường).
// Lan ngược theo import/export/part tối đa N tầng (mặc định 2). Bỏ file sinh tự động.
// Có .ua/knowledge-graph.json hoặc .understand-anything/ thì khớp thêm theo tên/tag node.

import 'dart:convert';
import 'dart:io';

final _importRe = RegExp(r'''^\s*(import|export|part)\s+['"]([^'"]+)['"]''');

String norm(String p) => p.replaceAll('\\', '/');

bool isGenerated(String p) =>
    p.contains('/l10n/gen/') || p.endsWith('.g.dart') || p.endsWith('.freezed.dart');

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

String packageName() {
  final f = File('pubspec.yaml');
  if (!f.existsSync()) return '';
  for (final l in f.readAsLinesSync()) {
    final m = RegExp(r'^name:\s*(\S+)').firstMatch(l);
    if (m != null) return m.group(1)!;
  }
  return '';
}

/// Từ khoá khớp tên/tag node trong đồ thị tri thức (nếu có) → thêm đường dẫn file.
Set<String> graphMatches(List<String> keys) {
  final out = <String>{};
  final candidates = <File>[
    File('.ua/knowledge-graph.json'),
    if (Directory('.understand-anything').existsSync())
      ...Directory('.understand-anything')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.json')),
  ];
  for (final f in candidates.where((f) => f.existsSync())) {
    try {
      final data = jsonDecode(f.readAsStringSync());
      final nodes = (data is Map ? data['nodes'] : null) as List? ?? const [];
      for (final n in nodes.whereType<Map>()) {
        final hay = '${n['name'] ?? ''} ${n['label'] ?? ''} ${(n['tags'] as List?)?.join(' ') ?? ''}'
            .toLowerCase();
        final path = (n['filePath'] ?? n['path'] ?? n['file'])?.toString();
        if (path != null && keys.any(hay.contains)) out.add(norm(path));
      }
    } catch (_) {}
  }
  return out;
}

void main(List<String> args) {
  var depth = 2;
  final keys = <String>[];
  for (var i = 0; i < args.length; i++) {
    if (args[i] == '--depth' && i + 1 < args.length) {
      depth = int.tryParse(args[++i]) ?? 2;
    } else {
      keys.add(args[i].toLowerCase());
    }
  }
  if (keys.isEmpty) {
    stderr.writeln('Dùng: dart .claude/skills/lead/scripts/impact.dart <từ khoá>... [--depth N]');
    exit(2);
  }
  final pkg = packageName();
  final files = <String>[
    for (final d in ['lib', 'test'])
      if (Directory(d).existsSync())
        ...Directory(d)
            .listSync(recursive: true)
            .whereType<File>()
            .map((f) => norm(f.path))
            .where((p) => p.endsWith('.dart') && !isGenerated(p)),
  ]..sort();
  final known = files.toSet();

  // Đồ thị ngược: target → các file import nó.
  final usedBy = <String, Set<String>>{};
  for (final f in files) {
    for (final line in File(f).readAsLinesSync()) {
      final m = _importRe.firstMatch(line);
      if (m == null) continue;
      final uri = m.group(2)!;
      String? target;
      if (pkg.isNotEmpty && uri.startsWith('package:$pkg/')) {
        target = 'lib/${uri.substring('package:$pkg/'.length)}';
      } else if (!uri.contains(':')) {
        target = resolve(f, uri);
      }
      if (target != null && known.contains(target)) {
        usedBy.putIfAbsent(target, () => {}).add(f);
      }
    }
  }

  final graph = graphMatches(keys).where(known.contains);
  final start = {
    ...files.where((f) => keys.any(f.toLowerCase().contains)),
    ...graph,
  };
  if (start.isEmpty) {
    stdout.writeln('Không file nào khớp: ${keys.join(', ')}');
    return;
  }

  final seen = {...start};
  final levels = <List<String>>[];
  var frontier = start.toList();
  for (var d = 0; d < depth && frontier.isNotEmpty; d++) {
    final next = <String>{};
    for (final f in frontier) {
      for (final u in usedBy[f] ?? const <String>{}) {
        if (seen.add(u)) next.add(u);
      }
    }
    levels.add(next.where((f) => f.startsWith('lib/')).toList()..sort());
    frontier = next.toList();
  }
  final tests = seen.where((f) => f.startsWith('test/')).toList()..sort();
  final startLib = start.where((f) => f.startsWith('lib/')).toList()..sort();

  stdout.writeln('Khởi đầu (${startLib.length}):');
  for (final f in startLib) {
    stdout.writeln('  $f');
  }
  for (var i = 0; i < levels.length; i++) {
    if (levels[i].isEmpty) continue;
    stdout.writeln('Dùng chúng — tầng ${i + 1} (${levels[i].length}):');
    for (final f in levels[i]) {
      stdout.writeln('  $f');
    }
  }
  stdout.writeln('Test liên quan (${tests.length}):');
  for (final f in tests) {
    stdout.writeln('  $f');
  }
}
