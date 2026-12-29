import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/services/auth_service.dart';
import 'package:my_tool_shed/widgets/app_navigation_scope.dart';
import 'package:my_tool_shed/widgets/language_selector.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/ad_constants.dart';
import '../widgets/ad_banner_widget.dart';

class SettingsPage extends StatefulWidget {
  final Function(Locale) onLocaleChanged;

  const SettingsPage({
    super.key,
    required this.onLocaleChanged,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final AuthService _authService = AuthService();
  bool _personalizedAds = true;
  bool _isDeletingAccount = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _personalizedAds = prefs.getBool('personalized_ads') ?? true;
      });
    }
  }

  Future<void> _setPersonalizedAds(bool value) async {
    setState(() {
      _personalizedAds = value;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('personalized_ads', value);
  }

  Future<void> _confirmDeleteAccount() async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.deleteAccountConfirmTitle),
        content: Text(l10n.deleteAccountConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.deleteAccount),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isDeletingAccount = true);
    try {
      await _authService.deleteCurrentAccount();
      if (!mounted) return;
      Navigator.of(context).popUntil((route) => route.isFirst);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.accountDeletedSuccess)),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      setState(() => _isDeletingAccount = false);
      final msg = e.code == 'requires-recent-login'
          ? l10n.deleteAccountRequiresRecentLogin
          : l10n.errorDeletingAccount(e.message ?? e.code);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDeletingAccount = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.errorDeletingAccount('$e')),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final navScope = AppNavigationScope.maybeOf(context);
    final currentThemeMode = navScope?.themeMode ?? ThemeMode.system;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settings),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              children: [
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.language),
                  trailing:
                      LanguageSelector(onLocaleChanged: widget.onLocaleChanged),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.brightness_6_outlined),
                  title: Text(l10n.appearance),
                  trailing: DropdownButton<ThemeMode>(
                    value: currentThemeMode,
                    underline: const SizedBox.shrink(),
                    onChanged: navScope == null
                        ? null
                        : (ThemeMode? newMode) {
                            if (newMode != null) {
                              navScope.onThemeModeChanged(newMode);
                            }
                          },
                    items: [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text(l10n.themeSystem),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text(l10n.themeLight),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text(l10n.themeDark),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  secondary: const Icon(Icons.privacy_tip_outlined),
                  title: Text(l10n.personalizedAds),
                  subtitle: Text(l10n.personalizedAdsSubtitle),
                  value: _personalizedAds,
                  onChanged: _setPersonalizedAds,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.appVersion),
                  trailing: const Text('3.1.0'),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: Text(
                    l10n.dangerZone,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                ListTile(
                  leading: _isDeletingAccount
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.delete_forever, color: Colors.red),
                  title: Text(
                    l10n.deleteAccount,
                    style: const TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(l10n.deleteAccountSubtitle),
                  onTap: _isDeletingAccount ? null : _confirmDeleteAccount,
                ),
              ],
            ),
          ),
          AdBannerWidget(
            adUnitId: AdConstants.getAdUnitId(
              AdConstants.settingsBannerAdUnitId,
            ),
          ),
        ],
      ),
    );
  }
}
