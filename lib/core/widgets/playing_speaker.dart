import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';
import 'app_icon.dart';

/// Loa đang phát (design Motion #9): hai sóng sáng lần lượt, chu kỳ 900 ms — sóng gần sáng nhất ở 30 %, sóng xa ở
/// 60 %, còn lại mờ 25 %. Giảm chuyển động: loa đứng yên, đủ hai sóng.
class PlayingSpeaker extends StatefulWidget {
  const PlayingSpeaker({super.key});

  static const cycle = Duration(milliseconds: 900);
  static const dim = 0.25;

  @override
  State<PlayingSpeaker> createState() => _PlayingSpeakerState();
}

class _PlayingSpeakerState extends State<PlayingSpeaker>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: PlayingSpeaker.cycle,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (AppMotion.reduced(context)) {
      _c
        ..stop()
        ..value = 0;
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Độ sáng một sóng: 25 % → 100 % ở [peak] (phần chu kỳ) → 25 %, tuyến tính.
  static double _wave(double t, double peak) {
    const dim = PlayingSpeaker.dim;
    final up = t <= peak ? t / peak : (1 - t) / (1 - peak);
    return dim + (1 - dim) * up;
  }

  @override
  Widget build(BuildContext context) {
    const size = AppSizes.iconHeader;
    const color = AppColors.onPrimary;
    final still = AppMotion.reduced(context);
    return AnimatedBuilder(
      animation: _c,
      builder: (_, _) => Stack(
        children: [
          const AppIconPart(AppIcons.volumeBody, size: size, color: color),
          Opacity(
            opacity: still ? 1 : _wave(_c.value, 0.3),
            child: const AppIconPart(
              AppIcons.volumeWaveNear,
              size: size,
              color: color,
            ),
          ),
          Opacity(
            opacity: still ? 1 : _wave(_c.value, 0.6),
            child: const AppIconPart(
              AppIcons.volumeWaveFar,
              size: size,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
