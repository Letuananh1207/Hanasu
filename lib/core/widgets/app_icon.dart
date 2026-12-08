import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Bộ icon (design 2026-12-08.6, artboard `Icons`): lưới 24, nét [stroke] 1.8, đầu và góc nét tròn, không tô, màu = màu
/// chữ. Ngoại lệ: dấu tích / gạch ngang trong vòng 22 dùng nét [strokeBadge] 2.5. Path chép nguyên từ
/// `design/source/Icons.dc.html` — không dùng gói icon có sẵn (Lucide trong Flutter nét 2, dày hơn thiết kế).
enum AppIcons {
  /// Nút mic.
  mic(
    '<rect x="9" y="3" width="6" height="11" rx="3"/><path d="M5 11a7 7 0 0 0 14 0M12 18v3"/>',
  ),

  /// Mic gạch (MicDenied, MicBlocked).
  micOff(
    '<path d="M9 9v2a3 3 0 0 0 5.1 2.1M15 9.3V6a3 3 0 0 0-5.7-1.3"/>'
    '<path d="M5 11a7 7 0 0 0 11.4 5.4M19 11a7 7 0 0 1-.6 2.8M12 18v3M3 3l18 18"/>',
  ),

  /// 5 vạch sóng (báo nhẹ "chưa nghe rõ", SttMissing).
  audioLines('<path d="M4 10v4M8 7v10M12 4v16M16 7v10M20 10v4"/>'),

  /// Loa + 2 sóng (nút loa nghe lại).
  volume(volumeBody + volumeWaveNear + volumeWaveFar),

  /// Loa + × (không có giọng đọc).
  volumeOff(
    '<path d="M11 5L6 9H3v6h3l5 4V5z"/><path d="M16 9l5 6M21 9l-5 6"/>',
  ),

  /// Bóng đèn (nút Gợi ý).
  hint(
    '<path d="M9 18h6M10 22h4M12 2a7 7 0 0 0-4 12.7V16h8v-1.3A7 7 0 0 0 12 2z"/>',
  ),

  /// X (Đóng màn / khay).
  close('<path d="M6 6l12 12M18 6L6 18"/>'),

  /// Ba chấm ngang (Cài đặt).
  more(
    '<circle cx="5" cy="12" r="1.2"/><circle cx="12" cy="12" r="1.2"/><circle cx="19" cy="12" r="1.2"/>',
  ),

  /// Dấu tích (Đạt, đã chọn, Đã ghi nhận) — luôn trong vòng, nét 2.5.
  check('<path d="M5 12l5 5L19 7"/>', strokeBadge),

  /// Gạch ngang (Chưa đạt) — trong vòng 22, nét 2.5.
  minus('<path d="M7 12h10"/>', strokeBadge),

  /// › (dòng mở tiếp).
  chevronRight('<path d="M9 6l6 6-6 6"/>'),

  /// ⌄ (ô chọn trường).
  chevronDown('<path d="M6 9l6 6 6-6"/>'),

  /// Hai thẻ chồng (Anki, deck).
  cards(
    '<rect x="4" y="7" width="13" height="13" rx="2.5"/><path d="M8 4h9.5A2.5 2.5 0 0 1 20 6.5V16"/>',
  ),

  /// Hai mũi tên vòng (đồng bộ lại).
  sync(
    '<path d="M20 11a8 8 0 0 0-14.5-4.5L4 8M4 13a8 8 0 0 0 14.5 4.5L20 16"/><path d="M4 4v4h4M20 20v-4h-4"/>',
  ),

  /// Vòng tròn + chấm than (lỗi, thiếu ô).
  alert('<circle cx="12" cy="12" r="9"/><path d="M12 7.5v5.5M12 16.3v.2"/>'),

  /// Khoá (quyền AnkiDroid).
  lock(
    '<rect x="5" y="10.5" width="14" height="9.5" rx="2.5"/><path d="M8.5 10.5V8a3.5 3.5 0 0 1 7 0v2.5"/>',
  ),

  /// Điện thoại (iOS chưa hỗ trợ).
  phone(
    '<rect x="7" y="3" width="10" height="18" rx="2.5"/><path d="M11 18h2"/>',
  ),

  /// 3 dòng có chấm đầu dòng — dòng "Từ chờ vào app" trong Cài đặt (2026-12-08.8).
  list('<path d="M9 6h11M9 12h11M9 18h11M4.5 6h.01M4.5 12h.01M4.5 18h.01"/>');

  const AppIcons(this.body, [this.strokeWidth = stroke]);

  /// Phần của [volume] — loa đang phát vẽ riêng từng phần để hai sóng sáng lần lượt (design Motion #9).
  static const volumeBody = '<path d="M11 5L6 9H3v6h3l5 4V5z"/>';
  static const volumeWaveNear = '<path d="M15.5 8.5a5 5 0 0 1 0 7"/>';
  static const volumeWaveFar = '<path d="M18.5 5.5a9 9 0 0 1 0 13"/>';

  /// SVG đủ cho một phần icon [body] (lưới 24, nét [strokeWidth]).
  static String svgOf(String body, [double strokeWidth = stroke]) =>
      '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 24 24" fill="none" stroke="#000" '
      'stroke-width="$strokeWidth" stroke-linecap="round" stroke-linejoin="round">$body</svg>';

  /// Nét mọi icon (token `icon.stroke`).
  static const stroke = 1.8;

  /// Nét dấu tích / gạch ngang trong vòng (token `icon.strokeBadge`).
  static const strokeBadge = 2.5;

  final String body;
  final double strokeWidth;

  String get svg => svgOf(body, strokeWidth);
}

class AppIcon extends StatelessWidget {
  const AppIcon(
    this.kind, {
    super.key,
    required this.size,
    required this.color,
  });

  final AppIcons kind;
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

/// Một phần của icon (vd. từng sóng của loa) — cùng lưới 24 và nét với [AppIcon], chồng lên nhau trong `Stack`.
class AppIconPart extends StatelessWidget {
  const AppIconPart(
    this.body, {
    super.key,
    required this.size,
    required this.color,
  });

  final String body;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SvgPicture.string(
        AppIcons.svgOf(body),
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      ),
    );
  }
}
