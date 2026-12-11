import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../bloc/tasks_cubit.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/task_categories.dart';
import '../../core/navigation/app_destinations.dart';
import '../../core/session/current_user.dart';
import '../../core/validation/validators.dart';
import '../../core/widgets/app_dialog_actions.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/custom_text_field.dart';
import '../../core/widgets/task_card.dart';
import '../../repositories/category_repository.dart';
import '../../repositories/preferences_repository.dart';
import '../../repositories/task_repository.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/history_screen.dart';
import '../household/household_screen.dart';
import '../profile/profile_screen.dart';

/// Categories tab: the Figma grid of household zones with live task counts.
///
/// The grid is a three-column layout on wide screens, matching the design
/// (16px gutters, 150px cards, 16px radius). Each card shows the zone emoji on
/// a tinted tile, inline edit/delete actions, a load bar and the number of
/// active (not completed) chores.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key, this.householdName = 'household name'});

  final String householdName;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

/// Order in which the zones appear in the Figma categories frame.
const List<TaskCategory> _figmaOrder = <TaskCategory>[
  taskCategoryKitchen,
  taskCategoryBathroom,
  taskCategoryLivingRoom,
  taskCategoryBedroom,
  taskCategoryShopping,
  taskCategoryYard,
];

/// Colors offered when creating or renaming a category.
const List<Color> _categoryPalette = <Color>[
  AppColors.coral,
  AppColors.primary,
  AppColors.categoryGold,
  AppColors.categoryMauve,
  AppColors.categoryRust,
  AppColors.olive,
];

/// Icons offered by the category dialog (Figma 140:2518), 7 per row.
const List<String> _iconChoices = <String>[
  '🍳',
  '🛁',
  '🛋️',
  '🛏️',
  '🛒',
  '🌿',
  '🚗',
  '💼',
  '📚',
  '🧹',
  '🔧',
  '💡',
  '🏃',
  '🐾',
];

/// Result of the create/edit dialog.
class _CategoryDraft {
  const _CategoryDraft({
    required this.emoji,
    required this.name,
    required this.description,
    required this.color,
  });

  final String emoji;
  final String name;
  final String description;
  final Color color;

  TaskCategory toCategory() => TaskCategory(
    emoji: emoji,
    name: name,
    description: description,
    color: color,
  );
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  TasksCubit? _localCubit;
  PreferencesRepository? _localPreferences;
  CategoryRepository? _localCategories;
  bool _initialized = false;

  /// True once the user changed something, so a late config restore cannot
  /// overwrite a fresh edit.
  bool _configTouched = false;

  /// Visible zones in display order. Seeded from the Figma order and then
  /// restored from the persisted category configuration.
  final List<TaskCategory> _categories = <TaskCategory>[..._figmaOrder];

  TasksCubit _resolveCubit() {
    try {
      return context.read<TasksCubit>();
    } catch (_) {
      return _localCubit ??= TasksCubit(
        repository: TaskRepository(),
        preferences: PreferencesRepository(),
      );
    }
  }

  PreferencesRepository _resolvePreferences() {
    try {
      return context.read<PreferencesRepository>();
    } catch (_) {
      return _localPreferences ??= PreferencesRepository();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    _restoreConfig();
    _resolveCubit().load();
  }

  @override
  void dispose() {
    _localCubit?.close();
    super.dispose();
  }

  void _openDestination(int index) {
    if (index == AppDestination.categories) return;
    final Widget screen = switch (index) {
      AppDestination.dashboard => DashboardScreen(
        householdName: widget.householdName,
      ),
      AppDestination.history => HistoryScreen(
        householdName: widget.householdName,
      ),
      AppDestination.household => HouseholdScreen(
        householdName: widget.householdName,
      ),
      AppDestination.profile => ProfileScreen(
        householdName: widget.householdName,
      ),
      _ => DashboardScreen(householdName: widget.householdName),
    };
    Navigator.of(context).pushReplacement(AppPageRoute(builder: (_) => screen));
  }

  CategoryRepository _resolveCategories() {
    try {
      return context.read<CategoryRepository>();
    } catch (_) {
      return _localCategories ??= CategoryRepository(
        preferences: _resolvePreferences(),
      );
    }
  }

  /// Firestore first (shared by the whole household), then the local config.
  Future<void> _restoreConfig() async {
    final CategoryRepository repository = _resolveCategories();
    List<TaskCategory>? restored = await repository.fetchCategories();
    if (restored == null) {
      final Map<String, dynamic>? config = await repository.fetchLocalConfig();
      if (config != null) restored = _categoriesFromConfig(config);
    }
    if (!mounted || _configTouched) return;
    if (restored != null) {
      setState(() {
        _categories
          ..clear()
          ..addAll(restored!);
      });
    }
    // First signed-in launch: publish the current zones to Firestore.
    await repository.seedIfEmpty(List<TaskCategory>.of(_categories));
  }

  List<TaskCategory>? _categoriesFromConfig(Map<String, dynamic> config) {
    if (config['categories'] is List) {
      final List<TaskCategory> restored = <TaskCategory>[];
      for (final Object? item in config['categories'] as List) {
        final TaskCategory? category = _categoryFromJson(item);
        if (category != null) restored.add(category);
      }
      return restored;
    }

    // Backwards compatibility with the older custom/edited/hidden schema.
    if (!config.containsKey('custom') &&
        !config.containsKey('edited') &&
        !config.containsKey('hidden')) {
      return null;
    }
    final Map<String, TaskCategory> edited = <String, TaskCategory>{};
    final Object? editedRaw = config['edited'];
    if (editedRaw is Map) {
      for (final MapEntry<Object?, Object?> entry in editedRaw.entries) {
        final TaskCategory? category = _categoryFromJson(entry.value);
        if (category != null) edited['${entry.key}'] = category;
      }
    }
    final Set<String> hidden = <String>{};
    final Object? hiddenRaw = config['hidden'];
    if (hiddenRaw is List) {
      hidden.addAll(hiddenRaw.whereType<String>());
    }
    final List<TaskCategory> restored = <TaskCategory>[
      for (final TaskCategory category in _figmaOrder)
        if (!hidden.contains(category.name)) edited[category.name] ?? category,
    ];
    final Object? customRaw = config['custom'];
    if (customRaw is List) {
      for (final Object? item in customRaw) {
        final TaskCategory? category = _categoryFromJson(item);
        if (category != null) restored.add(category);
      }
    }
    return restored;
  }

  TaskCategory? _categoryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? name = raw['name'];
    if (name is! String || name.trim().isEmpty) return null;
    final Object? emoji = raw['emoji'];
    final Object? color = raw['color'];
    final Object? description = raw['description'];
    return TaskCategory(
      emoji: emoji is String && emoji.trim().isNotEmpty ? emoji : '🏷️',
      name: name.trim(),
      description: description is String ? description.trim() : '',
      color: color is num ? Color(color.toInt()) : AppColors.coral,
    );
  }

  Future<void> _persistConfig() async {
    try {
      await _resolveCategories().saveCategories(
        List<TaskCategory>.of(_categories),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Не вдалося зберегти категорії в хмарі'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  int _activeCount(List<TaskData> tasks, TaskCategory category) {
    return tasks
        .where(
          (TaskData task) =>
              task.category.name == category.name &&
              task.status != TaskStatus.done,
        )
        .length;
  }

  Future<void> _createCategory() async {
    final _CategoryDraft? draft = await showAppModal<_CategoryDraft>(
      context,
      child: const _CategoryDialog(title: 'Нова категорія'),
    );
    if (draft == null || !mounted) return;
    setState(() {
      _configTouched = true;
      _categories.add(draft.toCategory());
    });
    await _persistConfig();
  }

  Future<void> _editCategory(int index) async {
    final TaskCategory original = _categories[index];
    final _CategoryDraft? draft = await showAppModal<_CategoryDraft>(
      context,
      child: _CategoryDialog(title: 'Редагування категорії', initial: original),
    );
    if (draft == null || !mounted) return;
    final TaskCategory updated = draft.toCategory();
    setState(() {
      _configTouched = true;
      _categories[index] = updated;
    });
    await _persistConfig();
    if (updated != original) {
      await _syncTasksToCategory(original, updated);
    }
  }

  /// Renamed/restyled zones keep their chores: every task that pointed at the
  /// old zone is moved to the new definition so counts never silently drop.
  Future<void> _syncTasksToCategory(TaskCategory from, TaskCategory to) async {
    final TasksCubit cubit = _resolveCubit();
    final List<TaskData> affected = cubit.state.tasks
        .where((TaskData task) => task.category.name == from.name)
        .toList();
    for (final TaskData task in affected) {
      await cubit.updateTask(task.copyWith(category: to));
    }
  }

  Future<void> _deleteCategory(int index) async {
    final TaskCategory category = _categories[index];
    final bool? confirmed = await showAppModal<bool>(
      context,
      child: _DeleteCategoryDialog(name: category.name),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _configTouched = true;
      _categories.removeAt(index);
    });
    await _persistConfig();
  }

  @override
  Widget build(BuildContext context) {
    final TasksCubit cubit = _resolveCubit();

    return BlocProvider<TasksCubit>.value(
      value: cubit,
      child: BlocBuilder<TasksCubit, TasksState>(
        builder: (BuildContext context, TasksState state) {
          final List<int> counts = <int>[
            for (final TaskCategory category in _categories)
              _activeCount(state.tasks, category),
          ];
          final int maxCount = counts.isEmpty
              ? 0
              : counts.reduce((int a, int b) => a > b ? a : b);

          return LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) {
              final bool narrow = constraints.maxWidth < 600;
              final int columns = constraints.maxWidth >= 1000
                  ? 3
                  : (constraints.maxWidth >= 640 ? 2 : 1);

              return AppShell(
                destinations: appSidebarDestinations(
                  overdueCount: state.overdueCount,
                ),
                selectedIndex: AppDestination.categories,
                householdName: widget.householdName,
                userName: currentUserDisplayName,
                userInitials: currentUserInitials,
                userPhotoUrl: currentUserPhotoUrl,
                title: 'Категорії',
                subtitle: 'Організуйте завдання за зонами та кімнатами',
                headerTrailing: _NewCategoryButton(
                  onPressed: _createCategory,
                  compact: narrow,
                ),
                onDestinationSelected: _openDestination,
                onUserTap: () => _openDestination(AppDestination.profile),
                child: CustomScrollView(
                  slivers: <Widget>[
                    SliverPadding(
                      padding: const EdgeInsets.all(24),
                      sliver: SliverGrid(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          mainAxisExtent: 151,
                        ),
                        delegate: SliverChildBuilderDelegate((
                          BuildContext context,
                          int index,
                        ) {
                          return _CategoryCard(
                            category: _categories[index],
                            activeCount: counts[index],
                            maxCount: maxCount,
                            onEdit: () => _editCategory(index),
                            onDelete: () => _deleteCategory(index),
                          );
                        }, childCount: _categories.length),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

/// Primary «+ Нова категорія» action in the page header (Figma 140:2167).
class _NewCategoryButton extends StatelessWidget {
  const _NewCategoryButton({required this.onPressed, this.compact = false});

  final VoidCallback onPressed;

  /// Phone header shows only the «+» glyph so the title keeps room.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: compact ? 40 : null,
      height: 40,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            height: 20 / 14,
          ),
        ),
        child: Text(compact ? '+' : '+ Нова категорія'),
      ),
    );
  }
}

/// A single 150px category card from Figma 140:2172.
class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.category,
    required this.activeCount,
    required this.maxCount,
    required this.onEdit,
    required this.onDelete,
  });

  final TaskCategory category;
  final int activeCount;
  final int maxCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    // The Figma bar is load-relative: the busiest zone sits at 75% so the
    // bar always keeps headroom. Reproduced from the mock 4/5 → 60% scale.
    final double fraction = maxCount == 0
        ? 0
        : (0.75 * activeCount / maxCount).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSoft, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  category.emoji,
                  style: const TextStyle(fontSize: 24, height: 32 / 24),
                ),
              ),
              const Spacer(),
              _CategoryAction(
                glyph: '✏',
                color: AppColors.faint,
                tooltip: 'Редагувати категорію',
                onTap: onEdit,
              ),
              const SizedBox(width: 4),
              _CategoryAction(
                glyph: '✕',
                color: AppColors.primarySoftened,
                tooltip: 'Видалити категорію',
                onTap: onDelete,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            category.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.heading,
              height: 24 / 16,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9999),
                  child: SizedBox(
                    height: 6,
                    child: Stack(
                      children: <Widget>[
                        Container(color: AppColors.background),
                        FractionallySizedBox(
                          widthFactor: fraction,
                          child: Container(color: category.color),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '$activeCount активних',
                style: GoogleFonts.inter(
                  fontSize: 11,
                  color: AppColors.faint,
                  height: 16.5 / 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 32px ✏/✕ button on a category card.
class _CategoryAction extends StatelessWidget {
  const _CategoryAction({
    required this.glyph,
    required this.color,
    required this.tooltip,
    required this.onTap,
  });

  final String glyph;
  final Color color;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: SizedBox(
          width: 32,
          height: 32,
          child: Center(
            child: Text(
              glyph,
              style: TextStyle(fontSize: 14, color: color, height: 20 / 14),
            ),
          ),
        ),
      ),
    );
  }
}

/// Create/edit dialog for a category card.
class _CategoryDialog extends StatefulWidget {
  const _CategoryDialog({required this.title, this.initial});

  final String title;
  final TaskCategory? initial;

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late String _emoji;
  late int _colorIndex;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initial?.name ?? '');
    _descriptionController = TextEditingController(
      text: widget.initial?.description ?? '',
    );
    // New categories start on the first icon of the Figma grid (140:2518);
    // edits keep whatever emoji the category already has.
    _emoji = widget.initial?.emoji ?? _iconChoices.first;
    _colorIndex = widget.initial == null
        ? 0
        : _categoryPalette.indexOf(widget.initial!.color);
    if (_colorIndex < 0) _colorIndex = 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _selectEmoji(String emoji) {
    setState(() => _emoji = emoji);
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      _CategoryDraft(
        emoji: _emoji,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        color: _categoryPalette[_colorIndex],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.inter(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: AppColors.textPrimary,
        height: 20 / 14,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color accent = _categoryPalette[_colorIndex];

    return AppModal(
      title: widget.title,
      width: 384,
      headerPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      bodyPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      titleFontSize: 16,
      titleFontWeight: FontWeight.w600,
      onClose: () => Navigator.of(context).pop(),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            _CategoryPreview(
              emoji: _emoji,
              name: _nameController.text.trim(),
              color: accent,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _nameController,
              labelText: 'Назва',
              hintText: 'Кухня',
              height: 40,
              validator: requiredValidator,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _descriptionController,
              labelText: "Опис (необов'язково)",
              hintText: 'Опис категорії...',
              height: 58,
              maxLines: 2,
              verticalPadding: 8,
            ),
            const SizedBox(height: 16),
            _sectionLabel('Колір'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: <Widget>[
                for (int index = 0; index < _categoryPalette.length; index++)
                  _ColorDot(
                    color: _categoryPalette[index],
                    selected: index == _colorIndex,
                    onTap: () => setState(() => _colorIndex = index),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            _sectionLabel('Іконка'),
            const SizedBox(height: 8),
            // Fixed 36px tiles, 8px gutters and 7 per row, as in Figma
            // 140:2518. The 300px box keeps the same column count instead of
            // stretching the tiles to the dialog width.
            SizedBox(
              width: 7 * 36 + 6 * 8,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  for (final String emoji in _iconChoices)
                    _IconChoice(
                      emoji: emoji,
                      selected: _emoji == emoji,
                      accent: accent,
                      onTap: () => _selectEmoji(emoji),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppDialogActions(
              cancelLabel: 'Скасувати',
              confirmLabel: 'Зберегти',
              onCancel: () => Navigator.of(context).pop(),
              onConfirm: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Live category preview card from Figma 140:2759.
class _CategoryPreview extends StatelessWidget {
  const _CategoryPreview({
    required this.emoji,
    required this.name,
    required this.color,
  });

  final String emoji;
  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              emoji,
              style: const TextStyle(fontSize: 30, height: 36 / 30),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  name.isEmpty ? 'Назва категорії' : name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.heading,
                    height: 20 / 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Попередній перегляд',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    color: AppColors.faint,
                    height: 16.5 / 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One 36px tappable emoji in the category icon grid (Figma 140:2518).
class _IconChoice extends StatelessWidget {
  const _IconChoice({
    required this.emoji,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  final String emoji;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? accent.withValues(alpha: 0.13)
              : AppColors.background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(emoji, style: const TextStyle(fontSize: 20, height: 1.2)),
      ),
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9999),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// Confirmation shown by the ✕ card action. Mirrors [DeleteTaskDialog] so the
/// destructive flow feels identical across tasks and categories.
class _DeleteCategoryDialog extends StatelessWidget {
  const _DeleteCategoryDialog({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return AppModal(
      title: 'Підтвердження видалення',
      width: 384,
      headerPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      bodyPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      titleFontSize: 16,
      titleFontWeight: FontWeight.w600,
      onClose: () => Navigator.of(context).pop(false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Color(0xFFFFF0F0),
              shape: BoxShape.circle,
            ),
            child: Text(
              '!',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.w500,
                color: AppColors.dangerHeading,
                height: 28 / 20,
              ),
            ),
          ),
          const SizedBox(height: 20),
          RichText(
            text: TextSpan(
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.label,
                height: 22.75 / 14,
              ),
              children: <InlineSpan>[
                const TextSpan(
                  text: 'Ви впевнені, що хочете видалити категорію ',
                ),
                TextSpan(
                  text: '«$name»',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.heading,
                    height: 22.75 / 14,
                  ),
                ),
                const TextSpan(text: '? Завдання залишаться в історії.'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppDialogActions(
            cancelLabel: 'Скасувати',
            confirmLabel: 'Видалити',
            onCancel: () => Navigator.of(context).pop(false),
            onConfirm: () => Navigator.of(context).pop(true),
            confirmBackground: AppColors.dangerStrong,
            confirmForeground: Colors.white,
          ),
        ],
      ),
    );
  }
}
