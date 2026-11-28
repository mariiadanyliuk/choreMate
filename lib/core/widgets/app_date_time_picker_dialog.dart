import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

import '../constants/app_colors.dart';
import 'app_dialog_actions.dart';
import 'app_field_row.dart';
import 'app_modal.dart';
import 'app_select_field.dart';

/// App-styled date and time picker shown by the task form's
/// «Інша дата й час…» option. Matches the modal language of the rest of the
/// app instead of the platform date/time dialogs.
class AppDateTimePickerDialog extends StatefulWidget {
  const AppDateTimePickerDialog({
    super.key,
    required this.initialValue,
    this.title = 'Оберіть дату й час',
  });

  final DateTime initialValue;
  final String title;

  @override
  State<AppDateTimePickerDialog> createState() =>
      _AppDateTimePickerDialogState();
}

class _AppDateTimePickerDialogState extends State<AppDateTimePickerDialog> {
  static const List<String> _weekdays = [
    'Пн',
    'Вт',
    'Ср',
    'Чт',
    'Пт',
    'Сб',
    'Нд',
  ];
  static const List<String> _months = [
    'Січень',
    'Лютий',
    'Березень',
    'Квітень',
    'Травень',
    'Червень',
    'Липень',
    'Серпень',
    'Вересень',
    'Жовтень',
    'Листопад',
    'Грудень',
  ];

  late DateTime _visibleMonth;
  late DateTime _selectedDate;
  late int _hour;
  late int _minute;

  @override
  void initState() {
    super.initState();
    final DateTime value = widget.initialValue;
    _selectedDate = DateTime(value.year, value.month, value.day);
    _visibleMonth = DateTime(value.year, value.month);
    _hour = value.hour;
    _minute = value.minute;
  }

  List<int> get _minutes {
    final List<int> values = [for (int m = 0; m < 60; m += 5) m];
    if (!values.contains(_minute)) {
      values
        ..add(_minute)
        ..sort();
    }
    return values;
  }

  void _changeMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta);
    });
  }

  void _selectDay(int day) {
    setState(() {
      _selectedDate = DateTime(_visibleMonth.year, _visibleMonth.month, day);
    });
  }

  void _save() {
    Navigator.of(context).pop(
      DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
        _hour,
        _minute,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppModal(
      title: widget.title,
      width: 420,
      headerPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      bodyPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
      titleFontSize: 18,
      titleFontWeight: FontWeight.w600,
      onClose: () => Navigator.of(context).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _MonthHeader(
            label: '${_months[_visibleMonth.month - 1]} ${_visibleMonth.year}',
            onPrevious: () => _changeMonth(-1),
            onNext: () => _changeMonth(1),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final String weekday in _weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      weekday,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.subtle,
                        height: 16 / 12,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          _CalendarGrid(
            month: _visibleMonth,
            selectedDate: _selectedDate,
            onSelect: _selectDay,
          ),
          const SizedBox(height: 16),
          AppFieldRow(
            gap: 12,
            breakpoint: 240,
            children: [
              AppSelectField<int>(
                label: 'Година',
                value: _hour,
                items: [for (int h = 0; h < 24; h++) h],
                itemLabel: (h) => h.toString().padLeft(2, '0'),
                onChanged: (value) => setState(() => _hour = value),
              ),
              AppSelectField<int>(
                label: 'Хвилина',
                value: _minute,
                items: _minutes,
                itemLabel: (m) => m.toString().padLeft(2, '0'),
                onChanged: (value) => setState(() => _minute = value),
              ),
            ],
          ),
          const SizedBox(height: 24),
          AppDialogActions(
            cancelLabel: 'Скасувати',
            confirmLabel: 'Обрати',
            onCancel: () => Navigator.of(context).pop(),
            onConfirm: _save,
          ),
        ],
      ),
    );
  }
}

/// Opens the app-styled date and time picker.
Future<DateTime?> showAppDateTimePicker(
  BuildContext context, {
  required DateTime initialValue,
  String title = 'Оберіть дату й час',
}) {
  return showAppModal<DateTime>(
    context,
    child: AppDateTimePickerDialog(initialValue: initialValue, title: title),
  );
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader({
    required this.label,
    required this.onPrevious,
    required this.onNext,
  });

  final String label;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _MonthArrow(
          icon: Icons.chevron_left_rounded,
          tooltip: 'Попередній місяць',
          onTap: onPrevious,
        ),
        Expanded(
          child: Center(
            child: Text(
              label,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.heading,
                height: 20 / 14,
              ),
            ),
          ),
        ),
        _MonthArrow(
          icon: Icons.chevron_right_rounded,
          tooltip: 'Наступний місяць',
          onTap: onNext,
        ),
      ],
    );
  }
}

class _MonthArrow extends StatelessWidget {
  const _MonthArrow({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 32,
            height: 32,
            child: Icon(icon, size: 20, color: AppColors.subtle),
          ),
        ),
      ),
    );
  }
}

class _CalendarGrid extends StatelessWidget {
  const _CalendarGrid({
    required this.month,
    required this.selectedDate,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime selectedDate;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final int daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final int leading = DateTime(month.year, month.month, 1).weekday - 1;
    final int cellCount = ((leading + daysInMonth) / 7).ceil() * 7;

    return Column(
      children: [
        for (int week = 0; week < cellCount ~/ 7; week++)
          Row(
            children: [
              for (int weekday = 0; weekday < 7; weekday++)
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final int index = week * 7 + weekday;
                      final int day = index - leading + 1;
                      if (day < 1 || day > daysInMonth) {
                        return const SizedBox(height: 36);
                      }
                      final DateTime date = DateTime(
                        month.year,
                        month.month,
                        day,
                      );
                      return _DayCell(
                        day: day,
                        selected: _isSameDay(date, selectedDate),
                        today: _isSameDay(date, DateTime.now()),
                        onTap: () => onSelect(day),
                      );
                    },
                  ),
                ),
            ],
          ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.today,
    required this.onTap,
  });

  final int day;
  final bool selected;
  final bool today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected
        ? Colors.white
        : (today ? AppColors.primary : AppColors.heading);

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: selected ? AppColors.primary : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: today && !selected
              ? const BorderSide(color: AppColors.primary, width: 0.8)
              : BorderSide.none,
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 32,
            child: Center(
              child: Text(
                '$day',
                style: GoogleFonts.inter(
                  fontSize: 13,
                  fontWeight: selected || today
                      ? FontWeight.w600
                      : FontWeight.w500,
                  color: foreground,
                  height: 18 / 13,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
