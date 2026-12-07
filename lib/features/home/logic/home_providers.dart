import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Số từ cần nói hôm nay (Trang chủ, R-PHIEN-4).
///
/// Chưa có logic thẻ / đồng bộ Anki → luôn 0. Khi làm R-VAO và R-LICH, thay bằng đếm thẻ đến hạn (gồm từ mới ≤ 5,
/// chờ người dùng xác nhận — điểm mở 9 trong docs/testing/quy_tac.md).
final dueTodayCountProvider = Provider<int>((ref) => 0);
