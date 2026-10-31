import '../widgets/task_card.dart';
import 'app_colors.dart';

/// The household zones from the dashboard dataset. Shared by the dashboard,
/// the task form selects and the future categories screen.
const TaskCategory taskCategoryKitchen = TaskCategory(
  emoji: '🍳',
  name: 'Кухня',
  color: AppColors.coral,
);

const TaskCategory taskCategoryShopping = TaskCategory(
  emoji: '🛒',
  name: 'Покупки',
  color: AppColors.categoryRust,
);

const TaskCategory taskCategoryLivingRoom = TaskCategory(
  emoji: '🛋️',
  name: 'Вітальня',
  color: AppColors.categoryGold,
);

const TaskCategory taskCategoryBathroom = TaskCategory(
  emoji: '🛁',
  name: 'Ванна кімната',
  color: AppColors.primary,
);

const TaskCategory taskCategoryYard = TaskCategory(
  emoji: '🌿',
  name: 'Двір',
  color: AppColors.olive,
);

const TaskCategory taskCategoryBedroom = TaskCategory(
  emoji: '🛏️',
  name: 'Спальня',
  color: AppColors.categoryMauve,
);

/// Every selectable category, in the dashboard order.
const List<TaskCategory> taskCategories = [
  taskCategoryKitchen,
  taskCategoryShopping,
  taskCategoryLivingRoom,
  taskCategoryBathroom,
  taskCategoryYard,
  taskCategoryBedroom,
];

/// Category label used inside dropdowns, e.g. «🍳 Кухня».
extension TaskCategoryLabel on TaskCategory {
  String get label => '$emoji $name';
}
