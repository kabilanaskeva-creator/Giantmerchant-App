import 'package:flutter/material.dart';

/// Date, Indian Rupee currency, and greeting formatting helpers.
class AppFormatters {
  AppFormatters._();

  static const List<String> _weekdays = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  /// Formats an amount in INR using Indian digit grouping, e.g. `₹0.00` or `₹1,25,450.00`.
  static String formatCurrency(double amount) {
    final isNegative = amount < 0;
    final absAmount = amount.abs();
    final fixed = absAmount.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    String grouped;
    if (intPart.length <= 3) {
      grouped = intPart;
    } else {
      final lastThree = intPart.substring(intPart.length - 3);
      final remaining = intPart.substring(0, intPart.length - 3);
      final buffer = StringBuffer();
      for (int i = 0; i < remaining.length; i++) {
        buffer.write(remaining[i]);
        final posFromRight = remaining.length - 1 - i;
        if (posFromRight > 0 && posFromRight % 2 == 0) {
          buffer.write(',');
        }
      }
      grouped = '${buffer.toString()},$lastThree';
    }

    return '${isNegative ? '-' : ''}₹$grouped.$decPart';
  }

  /// Formats a date as `28/11/26` (dd/MM/yy) matching the dashboard RangePicker.
  static String formatCompactDate(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    final yy = (date.year % 100).toString().padLeft(2, '0');
    return '$dd/$mm/$yy';
  }

  /// Formats a date as `02/11/2026` (dd/MM/yyyy) matching My Orders cards.
  static String formatSlashDate(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    final mm = date.month.toString().padLeft(2, '0');
    return '$dd/$mm/${date.year}';
  }

  /// Formats a date as `Saturday, 28 November 2026`.
  static String formatFullDate(DateTime date) {
    final weekday = _weekdays[date.weekday - 1];
    final month = _months[date.month - 1];
    return '$weekday, ${date.day} $month ${date.year}';
  }

  /// Formats a date as `28 Nov 2026`.
  static String formatReadableDate(DateTime date) {
    final month = _shortMonths[date.month - 1];
    return '${date.day} $month ${date.year}';
  }

  /// Formats short month name, e.g. `Dec`.
  static String formatShortMonth(DateTime date) => _shortMonths[date.month - 1];

  /// Formats month and year, e.g. `December 2026`.
  static String formatMonthYear(DateTime date) =>
      '${_months[date.month - 1]} ${date.year}';

  /// Formats a date without year, e.g. `07 Dec`.
  static String formatDayShortMonth(DateTime date) {
    final dd = date.day.toString().padLeft(2, '0');
    final month = _shortMonths[date.month - 1];
    return '$dd $month';
  }

  /// Formats a time as `03:24 PM`.
  static String formatTime(DateTime date) {
    final hour12 = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final minute = date.minute.toString().padLeft(2, '0');
    final period = date.hour >= 12 ? 'PM' : 'AM';
    return '${hour12.toString().padLeft(2, '0')}:$minute $period';
  }

  /// Returns dynamic greeting text (`Good morning,`, `Good afternoon,`, `Good evening,`).
  static String getGreeting(DateTime dateTime) {
    final hour = dateTime.hour;
    if (hour < 12) {
      return 'Good morning,';
    } else if (hour < 17) {
      return 'Good afternoon,';
    }
    return 'Good evening,';
  }

  static DateTime dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isWithinRange(DateTime target, DateTimeRange range) {
    final day = dateOnly(target);
    final start = dateOnly(range.start);
    final end = dateOnly(range.end);
    return !day.isBefore(start) && !day.isAfter(end);
  }
}
