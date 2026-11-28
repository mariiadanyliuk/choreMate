import 'package:material_ui/material_ui.dart';

import '../constants/app_colors.dart';
import 'app_choice_field.dart';
import 'app_dropdown.dart';

/// App-styled date choice field. Opens the same anchored dropdown used by the
/// other task-form selects, listing the next two weeks plus a custom option.
class AppDateChoiceField extends StatelessWidget {
  const AppDateChoiceField({
    super.key,
    this.label,
    required this.value,
    required this.onChanged,
    this.onPickCustom,
    this.height = 40,
    this.labelSpacing = 6,
  });

  final String? label;
  final String value;
  final ValueChanged<String> onChanged;
  final VoidCallback? onPickCustom;
  final double height;
  final double labelSpacing;

  static const String _customValue = '__custom__';
  static const List<String> _weekdays = [
    'Пн',
    'Вт',
    'Ср',
    'Чт',
    'Пт',
    'Сб',
    'Нд',
  ];

  Future<void> _open(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final DateTime? current = parseDateTime(value);
    final int hour = current?.hour ?? 9;
    final int minute = current?.minute ?? 0;

    final List<AppDropdownOption<String>> options = [
      for (int i = 0; i < 14; i++)
        _option(today.add(Duration(days: i)), hour, minute, i),
      const AppDropdownOption<String>(
        value: _customValue,
        label: 'Інша дата й час…',
        leading: Icon(
          Icons.calendar_today_outlined,
          size: 16,
          color: AppColors.subtle,
        ),
      ),
    ];

    final String? selected = await showAppDropdown<String>(
      context,
      selected: value,
      options: options,
    );
    if (selected == null) return;
    if (selected == _customValue) {
      onPickCustom?.call();
      return;
    }
    onChanged(selected);
  }

  AppDropdownOption<String> _option(
    DateTime date,
    int hour,
    int minute,
    int dayOffset,
  ) {
    final String time =
        '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
    final String day = date.day.toString().padLeft(2, '0');
    final String month = date.month.toString().padLeft(2, '0');
    final String label;
    if (dayOffset == 0) {
      label = 'Сьогодні, $time';
    } else if (dayOffset == 1) {
      label = 'Завтра, $time';
    } else {
      label = '${_weekdays[date.weekday - 1]}, $day.$month, $time';
    }
    return AppDropdownOption<String>(
      value: formatDateTime(date, hour, minute),
      label: label,
      leading: const Icon(
        Icons.calendar_today_outlined,
        size: 16,
        color: AppColors.subtle,
      ),
    );
  }

  /// Parses a stored `yyyy-MM-dd HH:mm` value.
  static DateTime? parseDateTime(String value) {
    final List<String> parts = value.trim().split(' ');
    if (parts.isEmpty) return null;
    final DateTime? date = DateTime.tryParse(parts.first);
    if (date == null) return null;
    if (parts.length < 2) return date;
    final List<String> time = parts[1].split(':');
    if (time.length != 2) return date;
    final int? hour = int.tryParse(time[0]);
    final int? minute = int.tryParse(time[1]);
    if (hour == null || minute == null) return date;
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  /// Formats a date and time as the stored `yyyy-MM-dd HH:mm` value.
  static String formatDateTime(DateTime date, int hour, int minute) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')} '
        '${hour.toString().padLeft(2, '0')}:'
        '${minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => AppChoiceField(
        label: label,
        value: value,
        leading: const Icon(
          Icons.calendar_today_outlined,
          size: 16,
          color: AppColors.subtle,
        ),
        onTap: () => _open(context),
        height: height,
        labelSpacing: labelSpacing,
      ),
    );
  }
}
