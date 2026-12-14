import 'package:shamsi_date/shamsi_date.dart';

/// Persian month names
const jMonths = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

/// Persian weekday names, index 0 = Saturday
const jWeekDays = ['شنبه', 'یکشنبه', 'دوشنبه', 'سه‌شنبه', 'چهارشنبه', 'پنجشنبه', 'جمعه'];
const jWeekDaysShort = ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج'];

const _faDigits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];

String fa(String input) {
  final sb = StringBuffer();
  for (final ch in input.split('')) {
    final code = ch.codeUnitAt(0);
    if (code >= 48 && code <= 57) {
      sb.write(_faDigits[code - 48]);
    } else {
      sb.write(ch);
    }
  }
  return sb.toString();
}

String money(num value, {bool withUnit = false, bool sign = false}) {
  final n = value.round();
  final neg = n < 0;
  final s = n.abs().toString();
  final out = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
    out.write(s[i]);
  }
  var res = fa(out.toString());
  if (sign && !neg) res = '+$res';
  if (neg) res = '-$res';
  return withUnit ? '$res تومان' : res;
}

String compact(num value) {
  if (value >= 1000000) {
    final v = value / 1000000;
    return '${fa(v.toStringAsFixed(v >= 10 ? 0 : 1))} م';
  }
  if (value >= 1000) {
    final v = value / 1000;
    return '${fa(v.toStringAsFixed(v >= 10 ? 0 : 1))} هـ';
  }
  return fa(value.round().toString());
}

Jalali toJ(DateTime d) => Jalali.fromDateTime(d);

String jDate(DateTime d) {
  final j = toJ(d);
  return '${fa(j.day.toString())} ${jMonths[j.month - 1]}';
}

String jDateFull(DateTime d) {
  final j = toJ(d);
  return '${jWeekDays[j.weekDay - 1]}، ${fa(j.day.toString())} ${jMonths[j.month - 1]} ${fa(j.year.toString())}';
}

String jDateShort(DateTime d) {
  final j = toJ(d);
  return '${fa(j.year.toString())}/${fa(j.month.toString().padLeft(2, '0'))}/${fa(j.day.toString().padLeft(2, '0'))}';
}

String jMonthTitle(DateTime d) {
  final j = toJ(d);
  return '${jMonths[j.month - 1]} ${fa(j.year.toString())}';
}

String clock(int minutesFromMidnight) {
  final h = (minutesFromMidnight ~/ 60) % 24;
  final m = minutesFromMidnight % 60;
  return fa('${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}');
}

String clockFromDate(DateTime d) => clock(d.hour * 60 + d.minute);

String durLabel(int minutes) {
  if (minutes < 60) return '${fa(minutes.toString())} دقیقه';
  final h = minutes ~/ 60;
  final m = minutes % 60;
  return m == 0
      ? '${fa(h.toString())} ساعت'
      : '${fa(h.toString())} ساعت و ${fa(m.toString())} دقیقه';
}

/// ISO day key, e.g. 2026-04-11 — used for storage & sorting.
String dayKey(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

DateTime parseDayKey(String key) {
  final p = key.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Saturday-based start of week
DateTime startOfWeek(DateTime d) {
  final dow = d.weekday; // 1=Mon .. 7=Sun
  final offset = (dow + 1) % 7; // Sat->0, Sun->1, Mon->2 ...
  return dateOnly(d.subtract(Duration(days: offset)));
}

/// Days in a Jalali month
int jMonthLength(int year, int month) => Jalali(year, month, 1).monthLength;

/// 0 = Saturday ... 6 = Friday for the 1st of a Jalali month
int jMonthStartIndex(int year, int month) {
  final d = Jalali(year, month, 1).toDateTime();
  return (d.weekday + 1) % 7;
}

DateTime jToDateTime(int year, int month, int day) =>
    Jalali(year, month, day).toDateTime();

String greeting(DateTime now) {
  final h = now.hour;
  if (h < 12) return 'صبح بخیر';
  if (h < 17) return 'وقت بخیر';
  return 'شب بخیر';
}

String relativeDay(DateTime d) {
  final today = dateOnly(DateTime.now());
  final diff = dateOnly(d).difference(today).inDays;
  if (diff == 0) return 'امروز';
  if (diff == 1) return 'فردا';
  if (diff == -1) return 'دیروز';
  if (diff > 1 && diff < 7) return '${fa(diff.toString())} روز آینده';
  if (diff < -1 && diff > -7) return '${fa((-diff).toString())} روز پیش';
  return jDateFull(d);
}
