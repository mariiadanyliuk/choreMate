import 'dart:async';

import 'package:chores_organizer/bloc/tasks_cubit.dart';

/// Runs before every test file. The Figma demo chores are dated September
/// 2026, so the automatic «Прострочено» status is evaluated against the
/// design date instead of the real clock; otherwise the expected Figma
/// counters would change as time passes.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TasksCubit.clock = () => DateTime(2026, 9, 23, 8);
  await testMain();
}
