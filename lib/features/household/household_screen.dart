import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/constants/app_colors.dart';
import '../../core/navigation/app_destinations.dart';
import '../../core/session/current_user.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_modal.dart';
import '../../core/widgets/app_page_content.dart';
import '../../core/widgets/app_page_route.dart';
import '../../core/widgets/app_shell.dart';
import '../../core/widgets/user_avatar.dart';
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
  static const String _inviteLink = 'https://choreMate.app/join/XK9-DAN';
  static const String _inviteCode = 'CODE: XK9-DAN';

  final List<_Member> _members = const [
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

  void _refreshInvite(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _copyLink() async {
    await Clipboard.setData(const ClipboardData(text: _inviteLink));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Посилання скопійовано'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _copyCode() async {
    await Clipboard.setData(const ClipboardData(text: _inviteCode));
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
    return AppShell(
      destinations: appSidebarDestinations(overdueCount: 4),
      selectedIndex: AppDestination.household,
      householdName: widget.householdName,
      userName: currentUserDisplayName,
      userInitials: currentUserInitials,
      userPhotoUrl: currentUserPhotoUrl,
      title: 'Домогосподарство',
      subtitle: '${widget.householdName} • ${_members.length} учасника',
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
              itemCount: _members.length,
              itemBuilder: (BuildContext context, int i) {
                return Padding(
                  padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
                  child: _MemberCard(member: _members[i]),
                );
              },
            ),
            const SizedBox(height: 24),
            _InvitePanels(
              link: _inviteLink,
              code: _inviteCode,
              onCopyLink: _copyLink,
              onCopyCode: _copyCode,
              onRefreshCode: () => _refreshInvite('Код оновлено'),
              onRefreshLink: () => _refreshInvite('Посилання оновлено'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Member {
  const _Member({
    required this.name,
    required this.role,
    required this.initials,
    required this.email,
    this.isAdmin = false,
  });

  final String name;
  final String role;
  final String initials;
  final String email;
  final bool isAdmin;
}

class _MemberCard extends StatelessWidget {
  const _MemberCard({required this.member});

  final _Member member;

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
          if (!member.isAdmin) ...[
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _SmallButton(label: 'Зробити адміном'),
                  const SizedBox(width: 8),
                  _SmallButton(label: '✕'),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _SmallButton extends StatelessWidget {
  const _SmallButton({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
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
      validity: 'Дійсний до 02.11.2026',
      onCopy: onCopyCode,
      onRefresh: onRefreshCode,
    );
    final Widget linkPanel = _InvitePanel(
      title: 'Посилання-запрошення',
      value: link,
      copyLabel: 'Копіювати посилання',
      validity: 'Дійсне до 02.11.2026',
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
/// monospaced value, copy/refresh buttons and the validity note.
class _InvitePanel extends StatelessWidget {
  const _InvitePanel({
    required this.title,
    required this.value,
    required this.copyLabel,
    required this.validity,
    required this.onCopy,
    required this.onRefresh,
  });

  final String title;
  final String value;
  final String copyLabel;
  final String validity;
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
          const SizedBox(height: 12),
          Text(
            validity,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.faint,
              height: 17 / 11,
            ),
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
