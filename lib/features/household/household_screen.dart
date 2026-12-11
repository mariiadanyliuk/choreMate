import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/task_assignees.dart';
import '../../core/navigation/app_destinations.dart';
import '../../core/session/current_user.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_dialog_actions.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/app_page_content.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/task_card.dart';
import '../../core/widgets/user_avatar.dart';
import '../../bloc/tasks_cubit.dart';
import '../../models/household.dart';
import '../../repositories/household_repository.dart';
import '../../repositories/preferences_repository.dart';
import '../../repositories/task_repository.dart';
import '../categories/categories_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../history/history_screen.dart';
import '../profile/profile_screen.dart';
import 'invitation_confirmation_dialog.dart';
import 'invite_member_dialog.dart';

/// Household management screen (Figma 141:3484): members plus the invitation
/// code/link cards.
class HouseholdScreen extends StatefulWidget {
  const HouseholdScreen({super.key, this.householdName = 'Сім’я Данилюк'});

  final String householdName;

  @override
  State<HouseholdScreen> createState() => _HouseholdScreenState();
}

class _HouseholdScreenState extends State<HouseholdScreen> {
  /// Placeholders until the household document arrives from Firestore.
  String _inviteLink = 'https://choreMate.app/join/XK9-DAN';
  String _inviteCode = 'CODE: XK9-DAN';

  /// Live members from Firestore (`households/{id}/members`).
  Stream<List<HouseholdMember>>? _membersStream;
  late HouseholdRepository _repository;

  /// Sample members removed while offline (tests / no Firebase).
  final Set<String> _removedOffline = <String>{};
  bool _refreshingCode = false;

  /// Live task list for the overdue badge next to «Дашборд» in the sidebar.
  late TasksCubit _tasksCubit;
  TasksCubit? _localTasksCubit;

  TasksCubit _resolveTasksCubit() {
    try {
      return context.read<TasksCubit>();
    } catch (_) {
      return _localTasksCubit ??= TasksCubit(
        repository: TaskRepository(),
        preferences: PreferencesRepository(),
      );
    }
  }

  @override
  void dispose() {
    _localTasksCubit?.close();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_membersStream != null) return;
    _tasksCubit = _resolveTasksCubit();
    if (!_tasksCubit.isLoaded) _tasksCubit.load();
    _repository = _resolveRepository();
    _membersStream = _repository.watchMembers();
    _loadInvite();
  }

  Future<void> _loadInvite() async {
    final Household? household = await _repository.getHousehold();
    if (!mounted || household == null || household.inviteCode.isEmpty) return;
    _applyCode(household.inviteCode);
  }

  void _applyCode(String code) {
    setState(() {
      _inviteCode = 'CODE: $code';
      _inviteLink = 'https://choreMate.app/join/$code';
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  /// «Оновити» on the code/link panels: a new code replaces the old one,
  /// which immediately stops working. The code itself never expires.
  Future<void> _refreshInvite() async {
    if (_refreshingCode) return;
    if (!_repository.isCloudAvailable) {
      _showMessage('Код оновлено');
      return;
    }
    setState(() => _refreshingCode = true);
    try {
      final String code = await _repository.refreshInviteCode();
      if (!mounted) return;
      _applyCode(code);
      _showMessage('Новий код: $code. Старий код більше не діє.');
    } on HouseholdException catch (e) {
      if (mounted) _showMessage(e.message);
    } finally {
      if (mounted) setState(() => _refreshingCode = false);
    }
  }

  Future<void> _removeMember(_Member member, _Member? admin) async {
    final bool? confirmed = await showAppModal<bool>(
      context,
      child: _RemoveMemberDialog(name: member.name),
    );
    if (confirmed != true || !mounted) return;
    if (_repository.isCloudAvailable) {
      try {
        await _repository.removeMember(member.id);
      } on HouseholdException catch (e) {
        if (mounted) _showMessage(e.message);
        return;
      }
    } else {
      setState(() => _removedOffline.add(member.email));
      // Online the Firestore stream updates the assignee list; offline do it
      // here so the removed member is no longer offered in the task form.
      householdAssignees.value = <TaskAssignee>[
        for (final TaskAssignee a in taskAssignees)
          if (a.initials != member.initials) a,
      ];
    }

    final int moved = await _reassignTasks(
      from: member.initials,
      to: _assigneeInitialsFor(admin),
    );
    if (!mounted) return;
    _showMessage(
      moved == 0
          ? '${member.name} вилучено з домогосподарства'
          : '${member.name} вилучено. Незавершених завдань передано '
                'адміністратору: $moved',
    );
  }

  /// Initials the task form knows for the household admin (the assignee
  /// list is the Figma family, so an unknown admin maps to its first entry).
  String _assigneeInitialsFor(_Member? admin) {
    final String? initials = admin?.initials;
    final bool known = taskAssignees.any(
      (TaskAssignee a) => a.initials == initials,
    );
    return known ? initials! : taskAssignees.first.initials;
  }

  /// Unfinished chores of a removed member go to the admin, so nothing is
  /// left without an owner. Completed chores keep their real executor for the
  /// history (4.1.10).
  Future<int> _reassignTasks({required String from, required String to}) async {
    if (from == to) return 0;
    final List<TaskData> affected = _tasksCubit.state.tasks
        .where(
          (TaskData task) =>
              task.assigneeInitials == from && task.status != TaskStatus.done,
        )
        .toList();
    for (final TaskData task in affected) {
      await _tasksCubit.updateTask(task.copyWith(assigneeInitials: to));
    }
    return affected.length;
  }

  HouseholdRepository _resolveRepository() {
    try {
      return context.read<HouseholdRepository>();
    } catch (_) {
      return FirestoreHouseholdRepository();
    }
  }

  /// Shown until Firestore answers, and when it is unavailable (tests).
  final List<_Member> _fallbackMembers = const [
    _Member(
      name: 'Марія Данилюк',
      role: 'Адміністратор',
      initials: 'МД',
      email: 'maria@home.ua',
      isAdmin: true,
    ),
    _Member(
      name: 'Петро Данилюк',
      role: 'Член родини',
      initials: 'ПД',
      email: 'petro@home.ua',
    ),
    _Member(
      name: 'Олена Данилюк',
      role: 'Член родини',
      initials: 'ОД',
      email: 'olesia@home.ua',
    ),
  ];

  void _openDashboard() {
    Navigator.of(context).pushReplacement(
      AppPageRoute(
        builder: (_) => DashboardScreen(householdName: widget.householdName),
      ),
    );
  }

  void _openProfile() {
    Navigator.of(context).pushReplacement(
      AppPageRoute(
        builder: (_) => ProfileScreen(householdName: widget.householdName),
      ),
    );
  }

  void _onDestinationSelected(int index) {
    switch (index) {
      case AppDestination.dashboard:
        _openDashboard();
        break;
      case AppDestination.categories:
        Navigator.of(context).pushReplacement(
          AppPageRoute(
            builder: (_) =>
                CategoriesScreen(householdName: widget.householdName),
          ),
        );
        break;
      case AppDestination.history:
        Navigator.of(context).pushReplacement(
          AppPageRoute(
            builder: (_) => HistoryScreen(householdName: widget.householdName),
          ),
        );
        break;
      case AppDestination.profile:
        _openProfile();
        break;
      default:
        break;
    }
  }

  Future<void> _openInvite() async {
    final String? email = await showAppModal<String>(
      context,
      child: InviteMemberDialog(householdName: widget.householdName),
    );
    if (email == null || !mounted) return;
    await showAppModal<void>(
      context,
      child: InvitationSentDialog(email: email),
    );
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(ClipboardData(text: _inviteLink));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Посилання скопійовано'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(ClipboardData(text: _inviteCode));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Код скопійовано'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<HouseholdMember>>(
      stream: _membersStream,
      builder:
          (
            BuildContext context,
            AsyncSnapshot<List<HouseholdMember>> snapshot,
          ) {
            final List<HouseholdMember>? remote = snapshot.data;
            final bool offline = remote == null || remote.isEmpty;
            final String? me = _repository.currentUserId;
            final List<_Member> members = offline
                ? _fallbackMembers
                      .where((_Member m) => !_removedOffline.contains(m.email))
                      .toList()
                : <_Member>[
                    for (final HouseholdMember member in remote)
                      _Member(
                        id: member.id,
                        name: member.displayName,
                        role: member.isAdmin ? 'Адміністратор' : 'Член родини',
                        initials: member.initials,
                        email: member.email,
                        isAdmin: member.isAdmin,
                      ),
                  ];
            // Only an admin may remove people (4.1.12); offline the sample
            // owner is the admin.
            final bool canManage =
                offline ||
                remote.any((HouseholdMember m) => m.id == me && m.isAdmin);
            return BlocBuilder<TasksCubit, TasksState>(
              bloc: _tasksCubit,
              buildWhen: (TasksState a, TasksState b) =>
                  a.overdueCount != b.overdueCount,
              builder: (BuildContext context, TasksState tasks) => _buildShell(
                members,
                canManage: canManage,
                me: me,
                overdueCount: tasks.overdueCount,
              ),
            );
          },
    );
  }

  Widget _buildShell(
    List<_Member> members, {
    required bool canManage,
    required int overdueCount,
    String? me,
  }) {
    return AppShell(
      destinations: appSidebarDestinations(overdueCount: overdueCount),
      selectedIndex: AppDestination.household,
      householdName: widget.householdName,
      userName: currentUserDisplayName,
      userInitials: currentUserInitials,
      userPhotoUrl: currentUserPhotoUrl,
      title: 'Домогосподарство',
      subtitle: '${widget.householdName} • ${members.length} учасника',
      headerTrailing: AppButton(
        label: '+ Запросити учасника',
        onPressed: _openInvite,
      ),
      onDestinationSelected: _onDestinationSelected,
      onUserTap: _openProfile,
      child: AppPageContent(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: members.length,
              itemBuilder: (BuildContext context, int i) {
                return Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                  child: _MemberCard(
                    member: members[i],
                    onRemove:
                        canManage && !members[i].isAdmin && members[i].id != me
                        ? () => _removeMember(
                            members[i],
                            members.where((_Member m) => m.isAdmin).firstOrNull,
                          )
                        : null,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            _InvitePanels(
              link: _inviteLink,
              code: _inviteCode,
              onCopyLink: _copyLink,
              onCopyCode: _copyCode,
              onRefreshCode: _refreshInvite,
              onRefreshLink: _refreshInvite,
            ),
          ],
        ),
      ),
    );
  }
}

class _Member {
  const _Member({
    this.id = '',
    required this.name,
    required this.role,
    required this.initials,
    required this.email,
    this.isAdmin = false,
  });

  final String id;
  final String name;
  final String role;
  final String initials;
  final String email;
  final bool isAdmin;
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member, this.onRemove});

  final _Member member;

  /// Shown as ✕ only to an admin, for non-admin members.
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSoft, width: 0.8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            initials: member.initials,
            size: 48,
            background: AppColors.primarySoft,
            foreground: AppColors.primary,
            fontSize: 16,
            imageUrl: currentUserPhotoFor(member.initials),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        member.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.heading,
                          height: 20 / 14,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: member.isAdmin
                              ? AppColors.primarySoft
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text(
                          member.role,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: member.isAdmin
                                ? AppColors.primary
                                : AppColors.subtle,
                            height: 17 / 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  member.email,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.faint,
                    height: 20 / 14,
                  ),
                ),
              ],
            ),
          ),
          if (onRemove != null) ...[
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: _SmallButton(
                label: '✕',
                tooltip: 'Вилучити з домогосподарства',
                onPressed: onRemove!,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({
    required this.label,
    required this.tooltip,
    required this.onPressed,
  });

  final String label;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(8),
        child: _box(),
      ),
    );
  }

  Widget _box() {
    return Container(
      height: 32,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.borderSoft, width: 0.8),
      ),
      child: Text(
        label,
        style: GoogleFonts.inter(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.subtle,
          height: 19.5 / 13,
        ),
      ),
    );
  }
}

class _InvitePanels extends StatelessWidget {
  const _InvitePanels({
    required this.link,
    required this.code,
    required this.onCopyLink,
    required this.onCopyCode,
    required this.onRefreshLink,
    required this.onRefreshCode,
  });

  final String link;
  final String code;
  final VoidCallback onCopyLink;
  final VoidCallback onCopyCode;
  final VoidCallback onRefreshLink;
  final VoidCallback onRefreshCode;

  @override
  Widget build(BuildContext context) {
    final Widget codePanel = _InvitePanel(
      title: 'Код запрошення',
      value: code,
      copyLabel: 'Копіювати код',
      onCopy: onCopyCode,
      onRefresh: onRefreshCode,
    );
    final Widget linkPanel = _InvitePanel(
      title: 'Посилання-запрошення',
      value: link,
      copyLabel: 'Копіювати посилання',
      onCopy: onCopyLink,
      onRefresh: onRefreshLink,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 640) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [codePanel, const SizedBox(height: 12), linkPanel],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: codePanel),
              const SizedBox(width: 12),
              Expanded(child: linkPanel),
            ],
          ),
        );
      },
    );
  }
}

/// One invitation card from the Figma pair (141:3616 / 141:3633): heading,
/// monospaced value and copy/refresh buttons. The code never expires, so
/// there is no validity note.
class _InvitePanel extends StatelessWidget {
  const _InvitePanel({
    required this.title,
    required this.value,
    required this.copyLabel,
    required this.onCopy,
    required this.onRefresh,
  });

  final String title;
  final String value;
  final String copyLabel;
  final VoidCallback onCopy;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderSoft, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.heading,
              height: 20 / 14,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            height: 40,
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.borderSoft, width: 0.8),
            ),
            child: Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.dmMono(
                fontSize: 14,
                color: AppColors.heading,
                height: 20 / 14,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _PanelButton(label: copyLabel, onPressed: onCopy),
              _PanelButton(label: 'Оновити', onPressed: onRefresh),
            ],
          ),
        ],
      ),
    );
  }
}

/// Compact 32px grey action used inside the invitation cards.
class _PanelButton extends StatelessWidget {
  const _PanelButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: label,
      onPressed: onPressed,
      height: 32,
      fontSize: 14,
      horizontalPadding: 12,
      background: AppColors.background,
      foreground: AppColors.heading,
      borderColor: AppColors.borderSoft,
    );
  }
}

/// Confirmation before removing a member (same look as the task delete
/// dialog, Figma 141:3995).
class _RemoveMemberDialog extends StatelessWidget {
  const _RemoveMemberDialog({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return AppModal(
      title: 'Вилучення учасника',
      width: 384,
      headerPadding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      bodyPadding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
      titleFontSize: 16,
      titleFontWeight: FontWeight.w600,
      onClose: () => Navigator.of(context).pop(false),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          RichText(
            text: TextSpan(
              style: GoogleFonts.inter(
                fontSize: 14,
                color: AppColors.label,
                height: 22.75 / 14,
              ),
              children: [
                const TextSpan(text: 'Вилучити '),
                TextSpan(
                  text: '«$name»',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.heading,
                    height: 22.75 / 14,
                  ),
                ),
                const TextSpan(
                  text:
                      ' з домогосподарства? Учасник втратить доступ до '
                      'спільних завдань.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          AppDialogActions(
            cancelLabel: 'Скасувати',
            confirmLabel: 'Вилучити',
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
