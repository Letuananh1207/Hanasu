import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/core/speech/morph_target_matcher.dart';
import 'package:hanasu/core/theme/app_motion.dart';
import 'package:hanasu/features/cards/data/models/card.dart';
import 'package:hanasu/features/practice/logic/practice_view_state.dart';

import '../fakes/cards.dart';
import '../fakes/morph_fixtures.dart';
import '../helpers/practice_harness.dart';

/// Tầng 3 không có tình huống: đường lùi nghĩa + nói một câu (SPEC §2a, §4).
void main() {
  group('R-CHAM-14: câu phải có từ đích và thêm một từ nội dung khác', () {
    final matcher = MorphTargetMatcher(FixtureTokenizer());

    Future<bool> other(String sentence) async {
      final span = await matcher.find(
        sentence,
        target: 'チャンス',
        reading: 'ちゃんす',
      );
      expect(span, isNotNull, reason: sentence);
      return matcher.hasOtherContentWord(sentence, span!);
    }

    test('theo từ loại Kuromoji', () async {
      expect(await other('チャンスだ'), isFalse);
      expect(await other('チャンスだよね'), isFalse);
      expect(await other('いいチャンスがあった'), isTrue);
    });

    test('không tách được từ → dự phòng: ngoài từ đích còn ≥ 2 chữ', () {
      expect(hasOtherTextOutside('チャンスだ。', (start: 0, end: 4)), isFalse);
      expect(hasOtherTextOutside('いいチャンス', (start: 2, end: 6)), isTrue);
    });

    testWidgets(
      'trên màn Luyện: chỉ nói từ đích → chưa đạt, nói tiếp được; nói thành câu → đạt',
      (tester) async {
        final h = Harness(tester, [
          card(
            target: 'チャンス',
            reading: 'ちゃんす',
            tier: CardTier.tier3,
            situations: const [],
            addedOn: day(-30),
          ),
        ]);
        await h.start();
        expect(h.view!.promptKind, PromptKind.sentence);
        expect(h.view!.prompt, 'từ bỏ, bỏ cuộc');
        // TimedNoSituation: nhãn "Nói một câu có từ", dưới là nghĩa.
        expect(find.text('Nói một câu có từ'), findsOneWidget);
        await h.say('チャンスだ');
        expect(h.view!.phase, isNot(PracticePhase.passed));
        expect(h.view!.phase.isFail, isFalse);
        // TimedNoSituationShort: báo nhẹ 3 giây, đồng hồ chạy tiếp.
        expect(h.view!.needSentence, isTrue);
        await tester.pump(AppMotion.fast);
        expect(find.text('Nói thành câu, thêm vài từ nữa'), findsOneWidget);
        expect(h.view!.timeRemaining, lessThan(1));
        await h.say('いいチャンスがあった');
        expect(h.view!.phase, PracticePhase.passed);
        await h.advance();
      },
    );
  });
}
