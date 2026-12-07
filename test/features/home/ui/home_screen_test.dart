import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/home/ui/home_screen.dart';

import '../../../helpers/pump_app.dart';

void main() {
  testWidgets('Home hiện lời chào', (tester) async {
    await tester.pumpApp(const HomeScreen());
    expect(find.text('Hôm nay mình luyện nói tiếng Nhật nhé!'), findsOneWidget);
  });
}
