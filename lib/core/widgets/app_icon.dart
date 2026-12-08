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
  ),

  /// Thẻ (hai thẻ chồng) — Kết nối Anki, nét 1.8.
  cards(
    '<rect x="4" y="7" width="13" height="13" rx="2.5"/><path d="M8 4h9.5A2.5 2.5 0 0 1 20 6.5V16"/>',
    1.8,
  ),

  /// Khoá (quyền AnkiDroid), nét 1.8.
  lock(
    '<rect x="5" y="10.5" width="14" height="9.5" rx="2.5"/><path d="M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"/>',
    1.8,
  ),

  /// Điện thoại (iOS chưa hỗ trợ), nét 1.8.
  phone(
    '<rect x="7" y="3" width="10" height="18" rx="2.5"/><path d="M11 18h2"/>',
    1.8,
  ),

  /// Cảnh báo (vòng tròn + chấm than), nét 1.8.
  warning(
    '<circle cx="12" cy="12" r="9"/><path d="M12 7.5v5.5M12 16.3v.2"/>',
    1.8,
  ),

  /// Cảnh báo, nét 2 (dòng lỗi dưới ô chọn trường).
  warningBold(
    '<circle cx="12" cy="12" r="9"/><path d="M12 7.5v5.5M12 16.3v.2"/>',
    2,
  ),

  /// Đồng bộ (hai mũi tên vòng), nét 1.8.
  sync(
    '<path d="M20 11a8 8 0 0 0-14.5-4.5L4 8M4 13a8 8 0 0 0 14.5 4.5L20 16"/><path d="M4 4v4h4M20 20v-4h-4"/>',
    1.8,
  ),

  /// Chevron phải, nét 1.8.
  chevronRight('<path d="M9 6l6 6-6 6"/>', 1.8),

  /// Chevron xuống, nét 1.8.
  chevronDown('<path d="M6 9l6 6 6-6"/>', 1.8),

  /// Dấu tích trong ô tích tròn / vòng "đã kết nối", nét 2.5.
  tick('<path d="M5 12.5l4.5 4.5L19 7.5"/>', 2.5),

  /// Mic gạch (MicDenied, MicBlocked), nét 1.8.
  micOff(
    '<path d="M9 9v2a3 3 0 0 0 5.1 2.1M15 9.3V6a3 3 0 0 0-5.7-1.3"/>'
    '<path d="M5 11a7 7 0 0 0 11.4 5.4M19 11a7 7 0 0 1-.6 2.8M12 18v3M3 3l18 18"/>',
    1.8,
  ),

  /// Sóng âm (SttMissing, báo nhẹ "Chưa nghe rõ"), nét 1.8.
  wave('<path d="M4 10v4M8 7v10M12 4v16M16 7v10M20 10v4"/>', 1.8),

  /// Loa gạch (không có giọng đọc, FailNoVoice), nét 1.8.
  speakerOff(
    '<path d="M11 5L6 9H3v6h3l5 4V5z"/><path d="M16 9l5 6M21 9l-5 6"/>',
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
  const AppIcon(
    this.kind, {
    super.key,
    required this.size,
    required this.color,
  });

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
