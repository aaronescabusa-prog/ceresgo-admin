import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/route_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/models/fare.dart';
import '../../data/models/user_account.dart';
import '../../state/app_scope.dart';
import '../../state/app_state.dart';
import '../announcements/announcements_page.dart';
import '../auth/auth_prompt.dart';
import '../notifications/notifications_page.dart';
import '../routes/route_detail_page.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final user = state.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: PageBody(
        onRefresh: state.refresh,
        children: <Widget>[
          if (user == null)
            _GuestProfile(state: state)
          else
            _SignedInProfile(state: state, user: user),
          Gap.lg,
          const SectionHeader(
            title: 'Information & privacy',
            subtitle: 'How this demonstration stores data on your device',
            icon: Icons.shield_outlined,
          ),
          Gap.sm,
          Card(
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: const Text('Data & privacy'),
                  subtitle: const Text(
                    'Local storage, community reports, and retention',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showPrivacy(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About CeresGo'),
                  subtitle: const Text('Version, scope, and demonstration notice'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showAbout(context),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Data & privacy'),
        content: const SingleChildScrollView(
          child: Text(
            'CeresGo stores reference data, favorites, notification read state, '
            'and queued reports locally so they remain available offline. '
            'Passwords for demonstration accounts are stored as hashes, never '
            'as plain text.\n\n'
            'Location is not collected automatically. A report uses the '
            'landmark or location description you enter. Community reports are '
            'visible to other users after moderation and may include the '
            'report time and source label.\n\n'
            'Signing out removes the local session, favorites, queued reports, '
            'and read state from this device. Production deployment must '
            'define retention, deletion, and Philippine data-protection '
            'requirements with authorized stakeholders.',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Row(
          children: <Widget>[
            Icon(Icons.directions_bus_filled_rounded, color: AppColors.navy),
            SizedBox(width: 9),
            Text('CeresGo Bohol'),
          ],
        ),
        content: const SingleChildScrollView(
          child: Text(
            'Passenger mobile app · version ${AppConfig.version}\n\n'
            'This build follows the CeresGo Bohol Complete System '
            'Documentation v1.2: route discovery, schedules, fare estimates, '
            'community reports, announcements, favorites, notifications, and '
            'offline reference data.\n\n'
            'CeresGo is an independent proposed student/developer project. It '
            'does not claim endorsement, ownership, partnership, or '
            'authorization from Ceres Bus. Sample routes, schedules, fares, '
            'and reports must be validated with authorized sources before '
            'operational use.',
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}

class _GuestProfile extends StatelessWidget {
  const _GuestProfile({required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: <Color>[AppColors.navy, Color(0xFF14508C)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Guest access',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Read-only public information',
                          style: TextStyle(
                            color: Color(0xCCFFFFFF),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const StatusPill(
                    label: 'GUEST',
                    tone: PillTone.gold,
                    dense: true,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              const Text(
                'Sign in to save favorite routes, submit timestamped community '
                'reports, and manage your passenger profile. Browsing routes, '
                'schedules, announcements, and fare estimates stays available '
                'without an account.',
                style: TextStyle(
                  color: Color(0xE6FFFFFF),
                  fontSize: 12.5,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: () => promptSignIn(context),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.navy,
                ),
                icon: const Icon(Icons.login_rounded, size: 19),
                label: const Text('Sign in'),
              ),
            ],
          ),
        ),
        Gap.md,
        const InfoBanner(
          tone: BannerTone.demo,
          title: 'Demonstration accounts',
          message:
              'Sign-in and registration are local to this build while the '
              'Laravel authentication endpoints are under development. '
              'Production registration always creates a User account only.',
        ),
      ],
    );
  }
}

class _SignedInProfile extends StatelessWidget {
  const _SignedInProfile({required this.state, required this.user});

  final AppState state;
  final UserAccount user;

  Future<void> _editProfile(BuildContext context) async {
    final result = await showModalBottomSheet<_ProfileEdit>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: _EditProfileSheet(user: user),
      ),
    );
    if (result == null) {
      return;
    }
    await state.updateProfile(
      name: result.name,
      phone: result.phone,
      passengerCategory: result.passengerCategory,
    );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated.')),
      );
    }
  }

  Future<void> _signOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign out?'),
        content: const Text(
          'This removes the local session, favorites, queued reports, and '
          'notification read state from this device.',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    await state.logout();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Signed out. Guest browsing remains available.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final category = FareCategory.byCode(user.passengerCategory);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: AppColors.navy,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Center(
                        child: Text(
                          initialsOf(user.name),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            user.name,
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            user.email,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: <Widget>[
                              const StatusPill(
                                label: 'USER',
                                tone: PillTone.navy,
                                icon: Icons.verified_user_outlined,
                                dense: true,
                              ),
                              const SizedBox(width: 6),
                              StatusPill(
                                label: category.label,
                                tone: PillTone.gold,
                                dense: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _editProfile(context),
                      tooltip: 'Edit profile',
                      icon: const Icon(Icons.edit_outlined, size: 20),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: user.phone ?? 'Not provided',
                ),
                _InfoRow(
                  icon: Icons.badge_outlined,
                  label: 'Passenger category',
                  value: category.label,
                ),
                _InfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Member since',
                  value: user.createdAt == null
                      ? 'Not available'
                      : formatDate(user.createdAt!),
                ),
              ],
            ),
          ),
        ),
        Gap.md,
        Row(
          children: <Widget>[
            Expanded(
              child: _StatCard(
                label: 'Favorites',
                value: '${state.favoriteRoutes.length}',
                icon: Icons.bookmark_outline_rounded,
                color: AppColors.amber,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _StatCard(
                label: 'Queued',
                value: '${state.queuedReportCount}',
                icon: Icons.cloud_upload_outlined,
                color: AppColors.warning,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: _StatCard(
                label: 'Unread',
                value: '${state.unreadNotificationCount}',
                icon: Icons.notifications_none_rounded,
                color: AppColors.blue,
              ),
            ),
          ],
        ),
        Gap.lg,
        SectionHeader(
          title: 'Favorite routes',
          subtitle: state.favoriteRoutes.isEmpty
              ? 'Save routes from Home or Find route'
              : pluralize(state.favoriteRoutes.length, 'saved route'),
          icon: Icons.bookmark_outline_rounded,
        ),
        Gap.sm,
        if (state.favoriteRoutes.isEmpty)
          const EmptyState(
            title: 'No favorite routes',
            message:
                'Tap the bookmark on any published route to save it here for '
                'quick access.',
            icon: Icons.bookmark_border_rounded,
          )
        else
          ...state.favoriteRoutes.map(
            (route) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: RouteCard(
                route: route,
                isFavorite: true,
                onFavorite: () => state.toggleFavorite(route.id),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => RouteDetailPage(routeId: route.id),
                  ),
                ),
              ),
            ),
          ),
        Gap.lg,
        const SectionHeader(
          title: 'Reference data & sync',
          subtitle: 'Cached data remains available when connectivity is lost',
          icon: Icons.sync_rounded,
        ),
        Gap.sm,
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _InfoRow(
                  icon: Icons.cloud_outlined,
                  label: 'Source',
                  value: state.dataSourceLabel,
                ),
                _InfoRow(
                  icon: Icons.tag_rounded,
                  label: 'Data version',
                  value: state.dataVersion,
                ),
                _InfoRow(
                  icon: Icons.update_rounded,
                  label: 'Last synchronized',
                  value: state.lastSyncedAt == null
                      ? 'Not available'
                      : formatDateTime(state.lastSyncedAt!),
                ),
                _InfoRow(
                  icon: Icons.outbox_outlined,
                  label: 'Queued reports',
                  value: '${state.queuedReportCount}',
                ),
                if (state.syncError != null) ...<Widget>[
                  const SizedBox(height: 8),
                  InfoBanner(
                    tone: BannerTone.warning,
                    message: state.syncError!,
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: state.isRefreshing
                            ? null
                            : () => state.refresh(),
                        icon: state.isRefreshing
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Refresh data'),
                      ),
                    ),
                    if (state.queuedReportCount > 0) ...<Widget>[
                      const SizedBox(width: 9),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: state.syncQueuedReports,
                          icon: const Icon(Icons.sync_rounded, size: 18),
                          label: const Text('Retry sync'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        Gap.lg,
        const SectionHeader(
          title: 'Account',
          subtitle: 'Notifications, announcements, and session',
          icon: Icons.manage_accounts_outlined,
        ),
        Gap.sm,
        Card(
          child: Column(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.notifications_none_rounded),
                title: const Text('Notifications'),
                subtitle: Text(
                  state.unreadNotificationCount == 0
                      ? 'No unread notifications'
                      : '${state.unreadNotificationCount} unread',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsPage(),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.campaign_outlined),
                title: const Text('Announcements'),
                subtitle: const Text('Published service notices'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const AnnouncementsPage(),
                  ),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.logout_rounded),
                title: const Text('Sign out'),
                subtitle: const Text('Remove local account data from this device'),
                onTap: () => _signOut(context),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileEdit {
  const _ProfileEdit({
    required this.name,
    required this.phone,
    required this.passengerCategory,
  });

  final String name;
  final String phone;
  final String passengerCategory;
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.user});

  final UserAccount user;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late String _category;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.user.name);
    _phoneController = TextEditingController(text: widget.user.phone ?? '');
    _category = widget.user.passengerCategory;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    if (name.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter your full name.')),
      );
      return;
    }
    Navigator.of(context).pop(
      _ProfileEdit(
        name: name,
        phone: _phoneController.text.trim(),
        passengerCategory: _category,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'Edit profile',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 4),
            Text(
              'Only permitted profile and preference information is stored.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline_rounded, size: 20),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone (optional)',
                prefixIcon: Icon(Icons.phone_outlined, size: 20),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Passenger category',
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: 7),
            Wrap(
              spacing: 7,
              runSpacing: 7,
              children: FareCategory.all.map((category) {
                final selected = _category == category.code;
                return ChoiceChip(
                  label: Text(category.label),
                  selected: selected,
                  onSelected: (_) => setState(() => _category = category.code),
                );
              }).toList(growable: false),
            ),
            const SizedBox(height: 8),
            Text(
              FareCategory.byCode(_category).description,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: _save,
              child: const Text('Save profile'),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 17, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.text,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 7),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10.5,
                ),
          ),
        ],
      ),
    );
  }
}
