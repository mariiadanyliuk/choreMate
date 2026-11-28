import 'package:material_ui/material_ui.dart';

/// Shared elevation tokens from the Figma design.
///
/// The selected filter pill («Усі», «Нове», «У процесі», «Виконано») uses a
/// two-layer drop shadow: a 1px offset blur-2 spread-1 layer and a 1px offset
/// blur-3 layer, both at 10% black. The same treatment is reused for pressed
/// buttons so every interactive surface behaves consistently.
class AppShadows {
  const AppShadows._();

  static const List<BoxShadow> raised = [
    BoxShadow(
      color: Color(0x1A000000),
      offset: Offset(0, 1),
      blurRadius: 2,
      spreadRadius: -1,
    ),
    BoxShadow(color: Color(0x1A000000), offset: Offset(0, 1), blurRadius: 3),
  ];
}
