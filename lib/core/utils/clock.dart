import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Đồng hồ — logic không gọi `DateTime.now()` trực tiếp, để test cố định giờ.
abstract interface class Clock {
  DateTime now();
}

final class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now();
}

final clockProvider = Provider<Clock>((ref) => const SystemClock());

/// Giờ bắt đầu ngày học mới (R-LICH-5): 4:00 sáng giờ máy, giống Anki.
const studyDayStartHour = 4;

/// Ngày học chứa thời điểm [t]: trước 4:00 thuộc ngày hôm trước. Trả về nửa đêm (giờ máy) của ngày đó.
DateTime studyDay(DateTime t) {
  final shifted = t.subtract(const Duration(hours: studyDayStartHour));
  return DateTime(shifted.year, shifted.month, shifted.day);
}

/// [day] cộng [days] ngày lịch (không lệch khi đổi giờ mùa hè).
DateTime addDays(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day + days);
