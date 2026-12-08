import 'package:flutter/widgets.dart';

/// Token chuyển động (`design_tokens.json` → `motion`, design 2026-12-08.6). Chuyển động chỉ để báo trạng thái đổi,
/// không trang trí. Máy bật "giảm chuyển động" → chỉ mờ [fast], không trượt / co giãn (xem [reduced]).
abstract final class AppMotion {
  /// Nhấn, mờ chữ, báo nhẹ, giảm chuyển động.
  static const fast = Duration(milliseconds: 150);

  /// Chuyển thẻ, hiện kết quả, thanh tiến độ.
  static const base = Duration(milliseconds: 250);

  /// Khay đáy mở, chuyển màn.
  static const slow = Duration(milliseconds: 300);

  /// Vào: chậm dần — cubic-bezier(0.2, 0, 0, 1).
  static const easeOut = Cubic(0.2, 0, 0, 1);

  /// Ra: nhanh dần — cubic-bezier(0.3, 0, 1, 1).
  static const easeIn = Cubic(0.3, 0, 1, 1);

  /// Độ trượt khi mờ vào (màn, kết quả).
  static const double shift = 8;

  /// Độ trượt khi chuyển thẻ.
  static const double shiftCard = 16;

  /// Máy bật "giảm chuyển động" (Android: tắt hiệu ứng; iOS: Reduce Motion).
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}
