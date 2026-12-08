import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/widgets/mic_button.dart';
import 'package:hanasu/features/practice/logic/practice_notifier.dart';

import '../../../fakes/cards.dart';
import '../../../helpers/practice_harness.dart';

void main() {
  testWidgets(
    '(L-1): rời màn Luyện lúc đang nghe → tắt micro, không để dịch vụ nhận giọng chạy tiếp',
    (tester) async {
      final h = Harness(tester, [card()]);
      await h.start();
      await h.n.holdStart();
      expect(h.speech.listening, isTrue);
      await tester.pumpWidget(const SizedBox());
      await tester.pump();
      expect(h.speech.listening, isFalse);
      expect(h.speech.cancels, 1);
    },
  );

  testWidgets(
    '(L-1): kiểm "máy nhận được tiếng Nhật" không trả lời → vẫn vào được thẻ đầu sau thời gian chờ',
    (tester) async {
      final h = Harness(tester, [card()]);
      h.speech.checkGate = Completer<void>();
      await h.start();
      await tester.pump(speechCheckWait);
      await tester.pump();
      expect(h.view, isNotNull);
      expect(find.byType(MicButton), findsOneWidget);
    },
  );
}
