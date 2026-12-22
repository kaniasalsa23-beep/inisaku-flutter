import 'package:intl/intl.dart';

class AppFormatters {
  AppFormatters._();

  static final NumberFormat _idrFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _decimalFormat = NumberFormat('#,##0', 'id_ID');

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];

  static const List<String> _fullMonths = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static String formatRupiah(double amount, {bool withSign = false, bool isIncome = true}) {
    final absVal = amount.abs().round();
    final formatted = _idrFormat.format(absVal);
    if (!withSign) {
      return amount < 0 ? '-$formatted' : formatted;
    }
    return isIncome ? '+$formatted' : '-$formatted';
  }

  static String formatThousand(double amount) {
    return _decimalFormat.format(amount.round());
  }

  static String formatCompactMillion(double amount) {
    if (amount == 0) return '0';
    if (amount >= 1000000) {
      final jt = amount / 1000000;
      if (jt == jt.roundToDouble()) {
        return '${jt.toInt()} jt';
      }
      return '${jt.toStringAsFixed(1)} jt';
    }
    if (amount >= 1000) {
      return '${(amount / 1000).round()} rb';
    }
    return amount.round().toString();
  }

  static String shortMonth(int month) {
    if (month < 1 || month > 12) return '';
    return _shortMonths[month - 1];
  }

  static String formatDateShort(DateTime date) {
    return '${date.day} ${_shortMonths[date.month - 1]} ${date.year}';
  }

  static String formatDateDayMonth(DateTime date) {
    return '${date.day} ${_shortMonths[date.month - 1]}';
  }

  static String formatDateLong(DateTime date) {
    return '${date.day} ${_fullMonths[date.month - 1]} ${date.year}';
  }

  static String formatMonthYearShort(DateTime date) {
    return '${_shortMonths[date.month - 1]} ${date.year}';
  }

  static String formatTime(DateTime date) {
    final h = date.hour.toString().padLeft(2, '0');
    final m = date.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}
