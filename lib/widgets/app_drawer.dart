import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/pages/community/community_page.dart';
import 'package:my_tool_shed/pages/dashboard_page.dart';
import 'package:my_tool_shed/pages/profile_page.dart';
import 'package:my_tool_shed/pages/settings_page.dart';
import 'package:my_tool_shed/pages/tools_page.dart';
import 'package:my_tool_shed/services/auth_service.dart';
import 'package:my_tool_shed/widgets/app_navigation_scope.dart';
import 'package:my_tool_shed/widgets/member_avatar.dart';

class AppDrawer extends StatefulWidget {
  final Function(Locale) onLocaleChanged;

  const AppDrawer({
    super.key,
    required this.onLocaleChanged,
  });

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final AuthService _authService = AuthService();
  late final Stream<User?> _authStream = _authService.authStateChanges;

  String _getUserDisplayName(User? user, AppLocalizations l10n) {
    final displayName = user?.displayName?.trim();
    if (displayName != null && displayName.isNotEmpty) {
      return displayName;
    }
    final emailPrefix = user?.email?.split('@').first.trim();
    if (emailPrefix != null && emailPrefix.isNotEmpty) {
      return emailPrefix;
    }
    return l10n.defaultUser;
  }

  String _getUserEmail(User? user, AppLocalizations l10n) {
    return user?.email ?? l10n.noEmailAvailable;
  }

  String _getUserInitial(User? user, AppLocalizations l10n) {
    final displayName = _getUserDisplayName(user, l10n).trim();
    if (displayName.isNotEmpty) {
      return displayName[0].toUpperCase();
    }
    return 'U';
  }

  void _navigateToSection(BuildContext context, AppSection section) {
    final navScope = AppNavigationScope.maybeOf(context);
    final navigator = Navigator.of(context);
    navigator.pop(); // Close drawer

    if (navScope != null) {
      navigator.popUntil((route) => route.isFirst);
      navScope.onSelectSection(section);
      return;
    }

    // Fallback if used outside AppNavigationScope
    Widget destination;
    switch (section) {
      case AppSection.dashboard:
        destination = DashboardPage(onLocaleChanged: widget.onLocaleChanged);
        break;
      case AppSection.tools:
        destination = ToolsPage(onLocaleChanged: widget.onLocaleChanged);
        break;
      case AppSection.community:
        destination = CommunityPage(onLocaleChanged: widget.onLocaleChanged);
        break;
      case AppSection.profile:
        destination = ProfilePage(onLocaleChanged: widget.onLocaleChanged);
        break;
    }
    navigator.pushReplacement(
      MaterialPageRoute(builder: (_) => destination),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final currentSection = AppNavigationScope.maybeOf(context)?.currentSection;

    return StreamBuilder<User?>(
      stream: _authStream,
      initialData: _authService.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        final photoUrl = user?.photoURL;

        return Drawer(
          child: Column(
            children: <Widget>[
              UserAccountsDrawerHeader(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                ),
                accountName: Text(_getUserDisplayName(user, l10n)),
                accountEmail: Text(_getUserEmail(user, l10n)),
                currentAccountPicture: MemberAvatar(
                  photoUrl: photoUrl,
                  fallbackInitial: _getUserInitial(user, l10n),
                  radius: 36,
                  backgroundColor: Colors.white,
                  foregroundColor: Theme.of(context).colorScheme.primary,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.home),
                title: Text(l10n.dashboard),
                selected: currentSection == AppSection.dashboard,
                onTap: () => _navigateToSection(context, AppSection.dashboard),
              ),
              ListTile(
                leading: const Icon(Icons.build),
                title: Text(l10n.allTools),
                selected: currentSection == AppSection.tools,
                onTap: () => _navigateToSection(context, AppSection.tools),
              ),
              ListTile(
                leading: const Icon(Icons.people),
                title: Text(l10n.community),
                selected: currentSection == AppSection.community,
                onTap: () => _navigateToSection(context, AppSection.community),
              ),
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(l10n.profile),
                selected: currentSection == AppSection.profile,
                onTap: () => _navigateToSection(context, AppSection.profile),
              ),
              const Spacer(),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.settings),
                title: Text(l10n.settings),
                onTap: () {
                  final navigator = Navigator.of(context);
                  navigator.pop();
                  navigator.push(
                    MaterialPageRoute(
                      builder: (_) => SettingsPage(
                        onLocaleChanged: widget.onLocaleChanged,
                      ),
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.logout),
                title: Text(l10n.logout),
                onTap: () async {
                  final navigator = Navigator.of(context);
                  navigator.pop(); // Close drawer
                  navigator.popUntil((route) => route.isFirst);
                  await _authService.signOut();
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
