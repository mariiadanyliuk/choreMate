import '../../repositories/auth_repository.dart';
import '../constants/task_assignees.dart';

/// Read-only views of the signed-in Firebase user used by the shared widgets
/// (sidebar card, top bar, task cards).
///
/// [AuthRepository] resolves Firebase lazily and returns null when it is not
/// available, so these getters are safe in widget tests and before sign-in.
final AuthRepository _authRepository = AuthRepository();

/// HTTPS photo of the signed-in user, or null when none is set.
String? get currentUserPhotoUrl {
  final String? url = _authRepository.currentUser?.photoURL;
  if (url == null || url.trim().isEmpty) return null;
  return url;
}

/// Display name of the signed-in user («Марія Данилюк» for the demo data).
String get currentUserDisplayName {
  final String? displayName = _authRepository.currentUser?.displayName;
  if (displayName == null || displayName.trim().isEmpty) {
    return 'Марія Данилюк';
  }
  return displayName.trim();
}

/// Email of the signed-in user («maria@home.ua» for the demo data).
String get currentUserEmail {
  final String? email = _authRepository.currentUser?.email;
  if (email == null || email.trim().isEmpty) return 'maria@home.ua';
  return email.trim();
}

/// Reloads the cached Firebase user so a screen opened later shows the latest
/// photo/name saved in a previous one.
Future<void> refreshCurrentUser() async {
  final user = _authRepository.currentUser;
  if (user == null) return;
  try {
    await user.reload();
  } catch (_) {
    // Offline or not initialised — keep the cached values.
  }
}

/// Two-letter initials of the signed-in user («МД» for the demo household).
String get currentUserInitials => initialsFromName(currentUserDisplayName);

/// Two-letter initials derived from any display name.
String initialsFromName(String name) {
  final List<String> parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'МД';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return '${parts[0].substring(0, 1)}${parts[1].substring(0, 1)}'.toUpperCase();
}

/// Photo to show for an assignee avatar when [assigneeInitials] belongs to the
/// signed-in user.
///
/// The demo tasks and household members use «МД» for the account owner
/// (Марія Данилюк), so that slot always follows the signed-in account even
/// when the account has a different display name.
///
/// Other household members show the photo stored on their member card in
/// Firestore (see [householdAssignees]).
String? currentUserPhotoFor(String assigneeInitials) {
  final String initials = assigneeInitials.trim().toUpperCase();
  if (initials == 'МД' || initials == currentUserInitials) {
    return currentUserPhotoUrl;
  }
  for (final TaskAssignee assignee in householdAssignees.value) {
    if (assignee.initials.toUpperCase() == initials) {
      final String? url = assignee.photoUrl;
      return url == null || url.trim().isEmpty ? null : url;
    }
  }
  return null;
}
