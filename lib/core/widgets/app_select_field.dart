import 'package:material_ui/material_ui.dart';

import 'app_choice_field.dart';
import 'app_dropdown.dart';

/// A labelled 40px dropdown matching the Figma task-form selects
/// (Категорія / Виконавець / Статус). Opens an anchored app-styled dropdown.
class AppSelectField<T> extends StatelessWidget {
  const AppSelectField({
    super.key,
    this.label,
    required this.value,
    required this.items,
    required this.itemLabel,
    required this.onChanged,
    this.itemLeading,
    this.height = 40,
    this.labelSpacing = 6,
  });

  final String? label;
  final T value;
  final List<T> items;
  final String Function(T) itemLabel;
  final ValueChanged<T> onChanged;

  /// Optional visual for the selected value and every row in the dropdown.
  final Widget Function(T)? itemLeading;

  final double height;
  final double labelSpacing;

  Future<void> _open(BuildContext context) async {
    final T? selected = await showAppDropdown<T>(
      context,
      selected: value,
      options: [
        for (final T item in items)
          AppDropdownOption<T>(
            value: item,
            label: itemLabel(item),
            leading: itemLeading?.call(item),
          ),
      ],
    );
    if (selected != null) onChanged(selected);
  }

  @override
  Widget build(BuildContext context) {
    return Builder(
      builder: (context) => AppChoiceField(
        label: label,
        value: itemLabel(value),
        leading: itemLeading?.call(value),
        onTap: () => _open(context),
        height: height,
        labelSpacing: labelSpacing,
      ),
    );
  }
}
