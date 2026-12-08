import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Vòng thời gian quanh nút mic (design: Timed): đường kính 116, nét 4, nền `track`, phần còn lại `textPrimary`,
/// đầu nét tròn, bắt đầu từ đỉnh theo chiều kim đồng hồ. **Không hiện số đếm** (SPEC §1).
class TimerRing extends StatelessWidget {
  const TimerRing({
    super.key,
    required this.remaining,
    required this.semanticLabel,
    required this.child,
  });

  /// Nhịp đồng hồ của màn Luyện — vòng trượt đều giữa hai nhịp.
  static const tickSmoothing = Duration(milliseconds: 50);

  /// Phần thời gian còn lại, 0–1.
  final double remaining;
  final String semanticLabel;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: AppSizes.timerRing,
      height: AppSizes.timerRing,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: Semantics(
              label: semanticLabel,
              image: true,
              // Tuyến tính theo giờ thật (design Motion #5): nội suy giữa hai nhịp đồng hồ, không easing; vẫn chạy khi
              // giảm chuyển động (là thông tin).
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: remaining.clamp(0.0, 1.0)),
                duration: tickSmoothing,
                builder: (_, value, _) =>
                    CustomPaint(painter: _RingPainter(value)),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.remaining);

  final double remaining;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = AppSizes.timerStroke;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    final track = Paint()
      ..color = AppColors.track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawOval(arcRect, track);
    if (remaining <= 0) return;
    final arc = Paint()
      ..color = AppColors.textPrimary
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, -math.pi / 2, 2 * math.pi * remaining, false, arc);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.remaining != remaining;
}
