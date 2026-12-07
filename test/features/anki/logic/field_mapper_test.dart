import 'package:flutter_test/flutter_test.dart';
import 'package:hanasu/features/anki/data/models/anki_catalog.dart';
import 'package:hanasu/features/anki/data/models/anki_config.dart';
import 'package:hanasu/features/anki/logic/field_mapper.dart';
import 'package:hanasu/features/anki/logic/mapping_draft.dart';

import '../../../fakes/anki_fake.dart';

AnkiNoteType type(List<String> fields) =>
    AnkiNoteType(id: 1, name: 't', fieldNames: fields);

void main() {
  group('plainText', () {
    test('bỏ thẻ HTML, âm thanh, giải mã thực thể, xuống dòng theo br/div', () {
      expect(
        plainText('<div>Từ bỏ&nbsp;&amp; bỏ cuộc</div><div>[sound:a.mp3]dòng 2</div>'),
        'Từ bỏ & bỏ cuộc\ndòng 2',
      );
      expect(plainText('A<br/>B<BR>  <br>C'), 'A\nB\nC');
      expect(plainText('<span style="x">  </span>'), '');
    });
  });

  test('targetText bỏ furigana và khoảng trắng', () {
    expect(targetText(' 諦[あきら]める'), '諦める');
    expect(targetText('気[き]を 配[くば]る'), '気を配る');
  });

  test('splitLines: mỗi dòng một tình huống, bỏ dòng trống', () {
    expect(splitLines('A<br><br>B\n<div>C</div>'), ['A', 'B', 'C']);
    expect(splitLines(''), isEmpty);
  });

  group('mapNote', () {
    const mapping = FieldMapping(
      target: 'Expression',
      reading: 'Reading',
      meaningVi: 'Meaning',
      situations: ['Situations'],
    );

    test('thiếu từ đích hoặc nghĩa → bỏ qua note', () {
      expect(mapNote(fakeNote(1, target: '').raw, coreType, mapping), isNull);
      expect(mapNote(fakeNote(1, meaning: '<br>').raw, coreType, mapping), isNull);
    });

    test('trường không còn trong note type → coi như rỗng', () {
      const gone = FieldMapping(target: 'Expression', meaningVi: 'Meaning', reading: 'Đã xoá');
      expect(mapNote(fakeNote(1).raw, coreType, gone)!.reading, '');
    });
  });

  group('guessMapping', () {
    test('đoán theo tên trường thường gặp', () {
      expect(
        guessMapping(type(['Expression', 'Reading', 'Meaning', 'Situations', 'Audio'])),
        const MappingDraft(
          target: 'Expression',
          reading: 'Reading',
          meaningVi: 'Meaning',
          situations: ['Situations'],
        ),
      );
      expect(
        guessMapping(type(['Từ vựng', 'Cách đọc', 'Nghĩa', 'Tình huống 1', 'Tình huống 2'])),
        const MappingDraft(
          target: 'Từ vựng',
          reading: 'Cách đọc',
          meaningVi: 'Nghĩa',
          situations: ['Tình huống 1', 'Tình huống 2'],
        ),
      );
    });

    test('không đoán được → trường thứ nhất là từ đích, thứ hai là nghĩa', () {
      expect(
        guessMapping(type(['Mặt A', 'Mặt B'])),
        const MappingDraft(target: 'Mặt A', meaningVi: 'Mặt B'),
      );
    });

    test('hết trường → để trống, note type "chưa ghép"', () {
      final d = guessMapping(type(['Mặt A']));
      expect(d, const MappingDraft(target: 'Mặt A'));
      expect(d.isComplete, isFalse);
      expect(d.toMapping(), isNull);
    });
  });
}
