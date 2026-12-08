import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/widgets/message_block.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('vòng tải: chỉ hiện nếu chờ quá 400 ms (design Motion #9)', (
    tester,
  ) async {
    await tester.pumpApp(const Center(child: LoadingSpinner()));
    final spinning = find.descendant(
      of: find.byType(LoadingSpinner),
      matching: find.byType(RotationTransition),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(spinning, findsNothing);
    await tester.pump(const Duration(milliseconds: 150));
    expect(spinning, findsOneWidget);
  });
}
