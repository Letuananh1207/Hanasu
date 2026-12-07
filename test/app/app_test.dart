import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/app/app.dart';
import 'package:hanasu/features/home/ui/home_screen.dart';

void main() {
  testWidgets('App dựng được và mở Trang chủ', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: HanasuApp()));
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
