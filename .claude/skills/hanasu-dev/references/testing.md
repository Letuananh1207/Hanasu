# Test

- Sửa lỗi → `/loi`, thêm test tái hiện lỗi (đỏ) trước rồi mới sửa code.
- Quy tắc nghiệp vụ → sổ `docs/testing/quy_tac.md`; test ở `test/rules/`, tên bắt đầu bằng mã:
  `test('R-HOC-4: học xong → đến hạn ngày mai', …)`. Kiểm bằng `dart tool/rule_trace.dart`.
- Test của `lib/a/b.dart` ở `test/a/b_test.dart`.

## Các tầng test đang có

| Tầng | Dùng khi | Mẫu |
|---|---|---|
| Unit test thuần | logic thuần, model, tiện ích | `test('…', () { expect(f(x), y); })` |
| Provider test | notifier + repository giả | `ProviderContainer.test(overrides: [...])` |
| Widget test | trạng thái giao diện một màn | `test/features/home/ui/home_screen_test.dart` |

## Helper dựng widget (`test/helpers/pump_app.dart`)

```dart
testWidgets('Trang chủ hiện số từ hôm nay', (tester) async {
  await tester.pumpApp(const HomeScreen(), overrides: [
    cardRepositoryProvider.overrideWithValue(FakeCardRepository(dueToday: 12)),
  ]);
  expect(find.text('12'), findsOneWidget);
});
```

`pumpApp(child, overrides: [...])` — có theme, l10n tiếng Việt, `ProviderScope`. Smoke test cả app:
`test/app/app_test.dart`.

## Bản giả

Đặt ở `test/fakes/<tên>_fake.dart` (tạo khi cần lần đầu), viết tay, cài đặt lớp trừu tượng của repository.
Chưa dùng mockito/mocktail.

## Không dựng được bằng test

Micro, nhận dạng giọng nói, phát âm thanh thật → bọc sau lớp trừu tượng ở `lib/core/`, test dùng bản giả; phần còn
lại ghi "cần thử máy".

## Lệnh

`flutter test -r failures-only test/<phần>` khi sửa · `flutter test` trước commit.
