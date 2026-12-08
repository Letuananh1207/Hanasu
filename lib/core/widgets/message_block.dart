import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import 'app_icon.dart';

/// Icon trong vòng khối thông báo; vòng xoay tải (design: 28, 32 — không có token riêng).
const _messageGlyph = 28.0;
const _spinnerSize = 32.0;

/// Khối thông báo căn giữa (trạng thái chặn): vòng icon 64 · tiêu đề `situation` · mô tả `body`.
class MessageBlock extends StatelessWidget {
  const MessageBlock({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.s8,
      0,
      AppSpacing.s8,
      AppSpacing.s40,
    ),
  });

  final AppIcons icon;
  final String title;

  /// Không có → chỉ tiêu đề (Đã vào app trống, Thiếu tình huống trống).
  final String? body;

  /// Trong khay: 0 8 40. Trên Trang chủ: không lề (bố cục `main` của Trang chủ lo).
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: AppSizes.messageIcon,
            height: AppSizes.messageIcon,
            decoration: const BoxDecoration(
              color: AppColors.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: AppIcon(
                icon,
                size: _messageGlyph,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          Semantics(
            header: true,
            child: Text(
              title,
              style: AppTextStyles.situation,
              textAlign: TextAlign.center,
            ),
          ),
          if (body case final body?) ...[
            const SizedBox(height: AppSpacing.s16),
            Text(
              body,
              style: AppTextStyles.body.copyWith(height: 1.5),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}

/// Vòng xoay tải 32: nền `track` nét 3, cung 1/4 `textPrimary` (design Motion #9): quay đều 900 ms, **chỉ hiện nếu
/// chờ quá 400 ms** — chờ ngắn hơn thì chỗ của vòng để trống, không nháy.
class LoadingSpinner extends StatefulWidget {
  const LoadingSpinner({super.key});

  static const delay = Duration(milliseconds: 400);
  static const turn = Duration(milliseconds: 900);

  @override
  State<LoadingSpinner> createState() => _LoadingSpinnerState();
}

class _LoadingSpinnerState extends State<LoadingSpinner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Timer? _wait;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: LoadingSpinner.turn);
    _wait = Timer(LoadingSpinner.delay, () {
      if (!mounted) return;
      setState(() => _visible = true);
      _c.repeat();
    });
  }

  @override
  void dispose() {
    _wait?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: _spinnerSize,
      child: !_visible
          ? null
          : RotationTransition(
              turns: _c,
              child: const CustomPaint(painter: _SpinnerPainter()),
            ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter();

  static const _stroke = 3.0;

  @override
  void paint(Canvas canvas, Size size) {
    // Thiết kế: vòng r 13 trong ô 32.
    final rect = (Offset.zero & size).deflate(_stroke);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = _stroke;
    canvas.drawOval(rect, paint..color = AppColors.track);
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi / 2,
      false,
      paint
        ..color = AppColors.textPrimary
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => false;
}
