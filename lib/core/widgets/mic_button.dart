import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'app_icon.dart';

/// Nút mic tròn đen (design: Main 96, Luyện 88). [ring] = vòng ngoài 10 màu `surfaceMuted`
/// (không chiếm chỗ trong bố cục, như `box-shadow` trong thiết kế).
///
/// Trang chủ dùng [onTap]; màn Luyện dùng [onHoldStart] / [onHoldEnd] ("Giữ để nói").
/// [listening] = true: mic đang nghe (design `PracticeListening`) — vòng trong 10 `track` + vòng ngoài 22 `surfaceMuted`.
/// API nhận giọng không báo âm lượng nên vòng ngoài đứng yên ở 22 (như khi giảm chuyển động).
/// [enabled] = false: mic tắt (design Fail*) — nền `track`, icon `textSecondary`, không vòng ngoài, không nhận thao tác.
class MicButton extends StatelessWidget {
  const MicButton({
    super.key,
    required this.size,
    required this.iconSize,
    this.ring = true,
    this.listening = false,
    this.enabled = true,
    this.semanticLabel,
    this.onTap,
    this.onHoldStart,
    this.onHoldEnd,
  });

  /// Cỡ ở Trang chủ: 96, icon 34. [enabled] = false: 0 từ / đang đồng bộ lần đầu (design `HomeEmpty`, `HomeSyncing`).
  const MicButton.home({
    Key? key,
    bool enabled = true,
    String? semanticLabel,
    VoidCallback? onTap,
  }) : this(
         key: key,
         size: AppSizes.micHome,
         iconSize: AppSizes.iconMicHome,
         enabled: enabled,
         semanticLabel: semanticLabel,
         onTap: onTap,
       );

  /// Cỡ ở màn Luyện: 88, icon 32.
  const MicButton.practice({
    Key? key,
    bool ring = true,
    bool listening = false,
    bool enabled = true,
    String? semanticLabel,
    VoidCallback? onHoldStart,
    VoidCallback? onHoldEnd,
  }) : this(
         key: key,
         size: AppSizes.micPractice,
         iconSize: AppSizes.iconMic,
         ring: ring,
         listening: listening,
         enabled: enabled,
         semanticLabel: semanticLabel,
         onHoldStart: onHoldStart,
         onHoldEnd: onHoldEnd,
       );

  final double size;
  final double iconSize;
  final bool ring;
  final bool listening;
  final bool enabled;
  final String? semanticLabel;
  final VoidCallback? onTap;
  final VoidCallback? onHoldStart;
  final VoidCallback? onHoldEnd;

  @override
  Widget build(BuildContext context) {
    final circle = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: enabled ? AppColors.textPrimary : AppColors.track,
        shape: BoxShape.circle,
        boxShadow: !ring || !enabled
            ? null
            : listening
            // Vẽ theo thứ tự: vòng ngoài trước, vòng trong đè lên.
            ? const [
                BoxShadow(
                  color: AppColors.surfaceMuted,
                  spreadRadius: AppSizes.micRingListening,
                ),
                BoxShadow(
                  color: AppColors.track,
                  spreadRadius: AppSizes.micRing,
                ),
              ]
            : const [
                BoxShadow(
                  color: AppColors.surfaceMuted,
                  spreadRadius: AppSizes.micRing,
                ),
              ],
      ),
      child: AppIcon(
        AppIconKind.mic,
        size: iconSize,
        color: enabled ? AppColors.onPrimary : AppColors.textSecondary,
      ),
    );
    if (!enabled) {
      return Semantics(
        button: true,
        enabled: false,
        label: semanticLabel,
        child: circle,
      );
    }
    return Semantics(
      button: true,
      toggled: listening ? true : null,
      label: semanticLabel,
      onTap: onTap,
      child: Listener(
        onPointerDown: onHoldStart == null ? null : (_) => onHoldStart!(),
        onPointerUp: onHoldEnd == null ? null : (_) => onHoldEnd!(),
        onPointerCancel: onHoldEnd == null ? null : (_) => onHoldEnd!(),
        child: GestureDetector(onTap: onTap, child: circle),
      ),
    );
  }
}
