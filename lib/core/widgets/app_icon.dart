import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Icon nét mảnh, đầu nét tròn — path và độ dày nét chép nguyên từ `design/source/*.dc.html`.
enum AppIconKind {
  /// Ba chấm (Cài đặt), nét 1.7.
  more(
    '<circle cx="5" cy="12" r="1.2"/><circle cx="12" cy="12" r="1.2"/><circle cx="19" cy="12" r="1.2"/>',
    1.7,
  ),

  /// Mic, nét 1.8.
  mic(
    '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/>',
    1.8,
  ),

  /// Đóng (X), nét 1.8.
  close('<path d="M6 6l12 12M18 6L6 18"/>', 1.8),

  /// Bóng đèn (Gợi ý), nét 1.7.
  hint(
    '<path d="M9 18h6M10 22h4M12 2a7 7 0 0 0-4 12.7V16h8v-1.3A7 7 0 0 0 12 2z"/>',
    1.7,
  ),

  /// Dấu tích (Đạt), nét 2.5.
  check('<path d="M5 12l5 5L19 7"/>', 2.5),

  /// Gạch ngang (Chưa đạt), nét 2.5.
  dash('<path d="M7 12h10"/>', 2.5),

  /// Loa (nghe lại âm mẫu), nét 1.8.
  speaker(
    '<path d="M11 5L6 9H3v6h3l5 4V5z"/><path d="M15.5 8.5a5 5 0 0 1 0 7"/><path d="M18.5 5.5a9 9 0 0 1 0 13"/>',
    1.8,
  );

  const AppIconKind(this.body, this.strokeWidth);

  final String body;
  final double strokeWidth;

  String get svg =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" '
      'stroke-width="$strokeWidth" stroke-linecap="round" stroke-linejoin="round">$body</svg>';
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.kind, {super.key, required this.size, required this.color});

  final AppIconKind kind;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.string(
        kind.svg,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      ),
    );
  }
}
