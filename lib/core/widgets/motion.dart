import 'package:flutter/widgets.dart';

import '../theme/app_motion.dart';

/// Mờ vào + trượt lên [AppMotion.shift] một lần khi xuất hiện (design Motion #6 thẻ kết quả).
/// Giảm chuyển động: chỉ mờ [AppMotion.fast].
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({super.key, required this.child});

  final Widget child;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this);
  late final _t = CurvedAnimation(parent: _c, curve: AppMotion.easeOut);
  bool _started = false;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    _reduced = AppMotion.reduced(context);
    _c
      ..duration = _reduced ? AppMotion.fast : AppMotion.base
      ..forward();
  }

  @override
  void dispose() {
    _t.dispose();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (_, child) => Opacity(
        opacity: _t.value,
        child: _reduced
            ? child
            : Transform.translate(
                offset: Offset(0, AppMotion.shift * (1 - _t.value)),
                child: child,
              ),
      ),
    );
  }
}

/// Chuyển thẻ (design Motion #2): đổi [turn] → nội dung cũ mờ + lùi trái [AppMotion.shiftCard] ([AppMotion.fast],
/// `easeIn`), nội dung mới vào từ phải ([AppMotion.base], `easeOut`). Giảm chuyển động: chỉ mờ [AppMotion.fast].
/// Chiếm hết chỗ cha cho (đặt trong `Expanded`).
class CardSwitcher extends StatelessWidget {
  const CardSwitcher({super.key, required this.turn, required this.child});

  final int turn;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    final current = ValueKey(turn);
    return AnimatedSwitcher(
      duration: reduced ? AppMotion.fast : AppMotion.base,
      reverseDuration: AppMotion.fast,
      switchInCurve: AppMotion.easeOut,
      switchOutCurve: AppMotion.easeIn,
      layoutBuilder: (top, previous) =>
          Stack(fit: StackFit.expand, children: [...previous, ?top]),
      transitionBuilder: (child, animation) {
        final incoming = child.key == current;
        return AnimatedBuilder(
          animation: animation,
          child: child,
          builder: (_, child) {
            final away = AppMotion.shiftCard * (1 - animation.value);
            return Opacity(
              opacity: animation.value,
              child: reduced
                  ? child
                  : Transform.translate(
                      offset: Offset(incoming ? away : -away, 0),
                      child: child,
                    ),
            );
          },
        );
      },
      child: KeyedSubtree(key: current, child: child),
    );
  }
}

/// Mờ chéo giữa hai nội dung (design Motion #7 mở gợi ý, #10 báo nhẹ): nội dung mới mờ vào trong [duration], nội dung
/// cũ mờ đi cùng lúc, đứng tại chỗ. [child] phải có key khác nhau cho mỗi nội dung. Giảm chuyển động: [AppMotion.fast].
class FadeSwitcher extends StatelessWidget {
  const FadeSwitcher({
    super.key,
    required this.child,
    this.duration = AppMotion.fast,
    this.alignment = Alignment.center,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.reduced(context) ? AppMotion.fast : duration,
      layoutBuilder: (top, previous) =>
          Stack(alignment: alignment, children: [...previous, ?top]),
      child: child,
    );
  }
}
