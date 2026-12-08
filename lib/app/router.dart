import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_motion.dart';
import '../features/anki/logic/anki_sync.dart';
import '../features/anki/ui/anki_sheet.dart';
import '../features/anki/ui/settings_sheet.dart';
import '../features/home/ui/home_screen.dart';
import '../features/practice/ui/practice_screen.dart';

/// Đường dẫn các màn (design/docs/navigation.json). App chỉ có 2 màn (SPEC §1).
abstract final class AppRoutes {
  static const home = '/';
  static const practice = '/practice';
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: [
      GoRoute(
        path: AppRoutes.home,
        pageBuilder: (context, state) => _fadePage(
          state,
          HomeScreen(
            onStart: () => context.push(AppRoutes.practice),
            // Cài đặt là khay trên Trang chủ, không phải route (navigation.json: route null, SPEC §1).
            onSettings: showSettingsSheet,
            onConnect: showAnkiSheet,
            onRetrySync: () => ref.read(ankiSyncProvider).run().ignore(),
          ),
        ),
      ),
      GoRoute(
        path: AppRoutes.practice,
        pageBuilder: (context, state) => _fadePage(
          state,
          PracticeScreen(
            onClose: () =>
                context.canPop() ? context.pop() : context.go(AppRoutes.home),
          ),
        ),
      ),
    ],
  );
});

/// Chuyển màn (design Motion #1): màn mới mờ vào + trượt lên [AppMotion.shift] trong 200 ms `easeOut`; màn cũ mờ đi
/// trong 100 ms đầu. Giảm chuyển động: chỉ mờ.
CustomTransitionPage<void> _fadePage(GoRouterState state, Widget child) =>
    CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: _screenFade,
      reverseTransitionDuration: _screenFade,
      transitionsBuilder: (context, animation, secondary, child) {
        final reduced = AppMotion.reduced(context);
        final enter = CurvedAnimation(
          parent: animation,
          curve: AppMotion.easeOut,
        );
        final leave = CurvedAnimation(
          parent: secondary,
          curve: const Interval(0, 0.5),
        );
        return FadeTransition(
          opacity: ReverseAnimation(leave),
          child: FadeTransition(
            opacity: enter,
            child: reduced
                ? child
                : AnimatedBuilder(
                    animation: enter,
                    child: child,
                    builder: (_, child) => Transform.translate(
                      offset: Offset(0, AppMotion.shift * (1 - enter.value)),
                      child: child,
                    ),
                  ),
          ),
        );
      },
    );

/// Màn mới mờ vào trong ngần này; màn cũ mờ đi trong nửa đầu (100 ms).
const _screenFade = Duration(milliseconds: 200);
