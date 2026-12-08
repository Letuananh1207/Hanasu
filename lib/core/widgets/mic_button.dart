import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import 'app_icon.dart';

/// Nút mic tròn đen (design: Main 96, Luyện 88). [ring] = vòng ngoài 10 màu `surfaceMuted`
/// (không chiếm chỗ trong bố cục, như `box-shadow` trong thiết kế).
///
/// Trang chủ dùng [onTap]; màn Luyện dùng [onHoldStart] / [onHoldEnd] ("Giữ để nói").
/// [listening] = true: mic đang nghe (design `PracticeListening`) — vòng trong 10 `track` + vòng ngoài `surfaceMuted`
/// co giãn theo [level] (âm lượng thật 0…1) từ 12 tới 22, làm mượt 80 ms; im lặng = 12, không "thở" giả. Giảm chuyển
/// động: vòng ngoài đứng ở 22 (design Motion #4).
/// Nhấn: thu nhỏ 0.94 trong 100 ms, thả: về 1.0 `fast` (Motion #3; giảm chuyển động thì không co).
/// [enabled] = false: mic tắt (design Fail*) — nền `track`, icon `textSecondary`, không vòng ngoài, không nhận thao tác.
class MicButton extends StatefulWidget {
  const MicButton({
    super.key,
    required this.size,
    required this.iconSize,
    this.ring = true,
    this.listening = false,
    this.level = 0,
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
    double level = 0,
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
         level: level,
         enabled: enabled,
         semanticLabel: semanticLabel,
         onHoldStart: onHoldStart,
         onHoldEnd: onHoldEnd,
       );

  /// Vòng ngoài lúc im lặng (design `Motion` #4: 12, tới [AppSizes.micRingListening] khi nói to).
  static const ringQuiet = 12.0;

  /// Làm mượt âm lượng (Motion #4).
  static const levelSmoothing = Duration(milliseconds: 80);

  /// Nhấn: thu nhỏ còn ngần này trong [pressDuration] (Motion #3).
  static const pressScale = 0.94;
  static const pressDuration = Duration(milliseconds: 100);

  final double size;
  final double iconSize;
  final bool ring;
  final bool listening;

  /// Âm lượng lúc đang nghe, 0…1.
  final double level;
  final bool enabled;
  final String? semanticLabel;
  final VoidCallback? onTap;
  final VoidCallback? onHoldStart;
  final VoidCallback? onHoldEnd;

  @override
  State<MicButton> createState() => _MicButtonState();
}

class _MicButtonState extends State<MicButton> {
  bool _pressed = false;

  void _press(bool pressed) {
    if (mounted && _pressed != pressed) setState(() => _pressed = pressed);
  }

  @override
  void didUpdateWidget(MicButton old) {
    super.didUpdateWidget(old);
    if (!widget.enabled) _pressed = false;
  }

  Widget _circle(double outer) {
    final w = widget;
    return Container(
      width: w.size,
      height: w.size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: w.enabled ? AppColors.textPrimary : AppColors.track,
        shape: BoxShape.circle,
        boxShadow: !w.ring || !w.enabled
            ? null
            : w.listening
            // Vẽ theo thứ tự: vòng ngoài trước, vòng trong đè lên.
            ? [
                BoxShadow(color: AppColors.surfaceMuted, spreadRadius: outer),
                const BoxShadow(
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
        AppIcons.mic,
        size: w.iconSize,
        color: w.enabled ? AppColors.onPrimary : AppColors.textSecondary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final reduced = AppMotion.reduced(context);
    final Widget circle = !w.listening || !w.ring || !w.enabled
        ? _circle(AppSizes.micRing)
        : reduced
        ? _circle(AppSizes.micRingListening)
        : TweenAnimationBuilder<double>(
            tween: Tween(
              end:
                  MicButton.ringQuiet +
                  (AppSizes.micRingListening - MicButton.ringQuiet) *
                      w.level.clamp(0.0, 1.0),
            ),
            duration: MicButton.levelSmoothing,
            builder: (_, outer, _) => _circle(outer),
          );
    if (!w.enabled) {
      return Semantics(
        button: true,
        enabled: false,
        label: w.semanticLabel,
        child: circle,
      );
    }
    return Semantics(
      button: true,
      toggled: w.listening ? true : null,
      label: w.semanticLabel,
      onTap: w.onTap,
      child: Listener(
        onPointerDown: (_) {
          _press(true);
          w.onHoldStart?.call();
        },
        onPointerUp: (_) {
          _press(false);
          w.onHoldEnd?.call();
        },
        onPointerCancel: (_) {
          _press(false);
          w.onHoldEnd?.call();
        },
        child: GestureDetector(
          onTap: w.onTap,
          child: AnimatedScale(
            scale: _pressed && !reduced ? MicButton.pressScale : 1,
            duration: _pressed ? MicButton.pressDuration : AppMotion.fast,
            curve: AppMotion.easeOut,
            child: circle,
          ),
        ),
      ),
    );
  }
}
