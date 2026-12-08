/// Khoảng cách, bo góc, kích thước. Nguồn: `design/tokens/design_tokens.json` (`spacing`, `radius`, `size`).
abstract final class AppSpacing {
  static const s2 = 2.0;
  static const s4 = 4.0;
  static const s6 = 6.0;
  static const s8 = 8.0;
  static const s10 = 10.0;
  static const s12 = 12.0;
  static const s14 = 14.0;
  static const s16 = 16.0;

  /// Padding thẻ kết quả.
  static const s18 = 18.0;

  /// Lề ngang header/footer.
  static const s20 = 20.0;
  static const s24 = 24.0;

  /// Lề ngang nội dung màn Luyện.
  static const s28 = 28.0;

  /// Lề ngang nội dung Trang chủ.
  static const s32 = 32.0;

  /// Lề dưới khay; thụt deck con.
  static const s34 = 34.0;
  static const s40 = 40.0;

  /// Lề dưới footer màn Luyện.
  static const s48 = 48.0;

  /// Lề dưới nội dung Trang chủ.
  static const s80 = 80.0;
}

abstract final class AppRadius {
  /// Vùng tô sáng từ đích.
  static const mark = 4.0;
  static const logo = 9.0;
  static const iconButton = 12.0;

  /// Ô chọn trường, khối cảnh báo, ô icon dòng Cài đặt.
  static const field = 12.0;

  /// Thẻ kết quả.
  static const card = 20.0;

  /// Bo tròn hoàn toàn: nút, thanh tiến độ, mic.
  static const pill = 999.0;
}

abstract final class AppSizes {
  static const micHome = 96.0;
  static const micPractice = 88.0;

  /// Vòng ngoài nút mic (màu `AppColors.surfaceMuted`).
  static const micRing = 10.0;

  /// Vòng ngoài tối đa khi mic đang nghe (design `micRingListening`).
  static const micRingListening = 22.0;

  /// Đường kính vòng thời gian; chạy theo chiều kim đồng hồ từ đỉnh, không hiện số.
  static const timerRing = 116.0;
  static const timerStroke = 4.0;
  static const progressHeight = 4.0;

  /// Vùng chạm tối thiểu.
  static const touchMin = 44.0;
  static const logo = 32.0;
  static const iconMicHome = 34.0;
  static const iconMic = 32.0;
  static const iconHeader = 22.0;
  static const iconHint = 18.0;

  /// Vòng tròn dấu tích "Đạt"; ô tích tròn của dòng chọn.
  static const badge = 22.0;

  /// Nút chính trong khay.
  static const buttonHeight = 52.0;

  /// Cao tối thiểu dòng chọn deck / trường.
  static const listRow = 52.0;

  /// Khay cao: khoảng từ đỉnh khung 390 × 844 (gồm thanh trạng thái `safeTop` 47; 2026-12-08.10, trước là 48).
  static const sheetTop = 59.0;

  /// Bố cục (design `Layout`, 2026-12-08.10). Thanh trạng thái trên khung vẽ (`safeTop`) — code dùng `SafeArea`; chỉ
  /// dùng để đổi mốc của thiết kế (tính từ đỉnh khung) sang khoảng dưới vùng an toàn.
  static const safeTop = 47.0;

  /// Từ mép dưới vùng an toàn trên tới header (header y 51–95).
  static const headerTop = 4.0;

  /// Từ đáy header tới đỉnh khối đề bài — đề neo cố định (y 183), không căn giữa.
  static const contentTop = 80.0;

  /// Từ đáy màn tới tâm nút chính (mic Luyện, "Bắt đầu", nút đen) — tâm ở y 676 trên mọi màn.
  static const actionCenterFromBottom = 168.0;
  static const sheetHandleWidth = 36.0;
  static const sheetHandleHeight = 4.0;

  /// Vòng icon khối thông báo.
  static const messageIcon = 64.0;
}
