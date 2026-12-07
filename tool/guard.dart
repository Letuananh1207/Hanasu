// Chốt chặn gộp cho hook Stop của Claude và git pre-commit. Dart thuần.
//
//   dart tool/guard.dart stop         hook Stop: đọc JSON stdin; lỗi → stderr + thoát 2
//   dart tool/guard.dart pre-commit   git pre-commit: lỗi → in báo cáo + thoát 1
//
// Chỉ chặn: lỗi E của tool/check.dart trên file vừa đổi + lỗi biên dịch (dart analyze, mức error)
// trên file .dart vừa đổi. Cảnh báo và info cho qua. Không lỗi → im lặng, thoát 0.

import 'dart:convert';
import 'dart:io';

ProcessResult run(String exe, List<String> args) => Process.runSync(exe, args,
    runInShell: true, stdoutEncoding: utf8, stderrEncoding: utf8);

List<String> lines(Object? s) => const LineSplitter().convert('${s ?? ''}');

List<String> gitLines(List<String> args) {
  final r = run('git', args);
  if (r.exitCode != 0) return const [];
  return lines(r.stdout).map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
}

List<String> changedDart() {
  final hasHead = run('git', ['rev-parse', '--verify', '-q', 'HEAD']).exitCode == 0;
  final files = <String>{
    ...(hasHead
        ? gitLines(['diff', '--name-only', 'HEAD'])
        : gitLines(['ls-files', '--cached'])),
    ...gitLines(['ls-files', '--others', '--exclude-standard']),
  };
  return files
      .map((f) => f.replaceAll('\\', '/'))
      .where((f) => f.endsWith('.dart') && File(f).existsSync())
      .where((f) => !f.startsWith('lib/l10n/gen/'))
      .toList()
    ..sort();
}

/// Chỉ giữ các khối `E-…` trong đầu ra của check.dart.
String checkErrors() {
  final r = run('dart', ['tool/check.dart', '--changed', '--report', '--max=30']);
  final keep = StringBuffer();
  var inE = false;
  for (final l in lines(r.stdout)) {
    if (l.startsWith('E-')) {
      inE = true;
    } else if (l.startsWith('W-')) {
      inE = false;
    }
    if (inE) keep.writeln(l);
  }
  return keep.toString();
}

String analyzeErrors(List<String> files) {
  if (files.isEmpty) return '';
  final r = run('dart', ['analyze', '--no-fatal-warnings', ...files]);
  final errs = lines(r.stdout)
      .followedBy(lines(r.stderr))
      .where((l) => l.trimLeft().startsWith('error '))
      .toList();
  if (errs.isEmpty) return '';
  return 'Lỗi biên dịch (dart analyze):\n${errs.map((e) => '  ${e.trim()}').join('\n')}\n';
}

Future<void> main(List<String> args) async {
  final mode = args.isEmpty ? 'pre-commit' : args.first;
  Map<String, dynamic> input = const {};
  if (mode == 'stop') {
    try {
      final text = (await utf8.decoder.bind(stdin).join()).trim();
      if (text.isNotEmpty) input = jsonDecode(text) as Map<String, dynamic>;
    } catch (_) {
      // JSON hỏng thì coi như lần chặn đầu.
    }
  }

  final files = changedDart();
  final report = '${checkErrors()}${analyzeErrors(files)}';
  if (report.isEmpty) exit(0);

  if (mode == 'stop') {
    if (input['stop_hook_active'] == true) {
      stdout.writeln(jsonEncode({
        'systemMessage':
            'guard: vẫn còn lỗi E / lỗi biên dịch sau một lần chặn — chạy `dart tool/guard.dart pre-commit` để xem.',
      }));
      exit(0);
    }
    stderr.write(report);
    stderr.writeln('Sửa các lỗi trên rồi mới báo xong.');
    exit(2);
  }

  stdout.write(report);
  stdout.writeln('Commit bị chặn. Bỏ qua tạm: git commit --no-verify');
  exit(1);
}
