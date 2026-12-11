import 'dart:async';

import '../../models/household.dart';
import '../../repositories/household_repository.dart';
import '../constants/task_assignees.dart';

StreamSubscription<List<HouseholdMember>>? _membersSubscription;

/// Keeps [householdAssignees] equal to the live member list of the signed-in
/// user's household, so the task form, task details and the history filter
/// offer the real people (a removed member disappears, a joined one appears).
///
/// Called when the dashboard opens; calling it again (another user, another
/// household) replaces the previous subscription.
void syncHouseholdAssignees(HouseholdRepository repository) {
  _membersSubscription?.cancel();
  _membersSubscription = repository.watchMembers().listen(
    (List<HouseholdMember> members) {
      householdAssignees.value = members.isEmpty
          ? sampleAssignees
          : <TaskAssignee>[
              for (final HouseholdMember member in members)
                TaskAssignee(
                  name: member.displayName,
                  initials: member.initials,
                  photoUrl: member.photoUrl,
                ),
            ];
    },
    onError: (Object _) {
      // Offline / no access: keep the last known list.
    },
  );
}
