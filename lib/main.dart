import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/borrow_request.dart';
import 'package:my_tool_shed/pages/community/community_page.dart';
import 'package:my_tool_shed/pages/dashboard_page.dart';
import 'package:my_tool_shed/pages/login_page.dart';
import 'package:my_tool_shed/pages/profile_page.dart';
import 'package:my_tool_shed/pages/tools_page.dart';
import 'package:my_tool_shed/services/auth_service.dart';
import 'package:my_tool_shed/services/community_service.dart';
import 'package:my_tool_shed/services/notification_service.dart';
import 'package:my_tool_shed/utils/ad_constants.dart';
import 'package:my_tool_shed/utils/logger.dart';
import 'package:my_tool_shed/widgets/app_navigation_scope.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'firebase_options.dart';

Future<void> loadEnvFile() async {
  try {
    await dotenv.load(fileName: '.env');
    AppLogger.info('Loaded environment configuration from .env');
  } catch (e) {
    AppLogger.warning(
        'Could not load .env asset ($e). Falling back to default project identifiers.');
    dotenv.testLoad(fileInput: '''
FIREBASE_PROJECT_ID=my-tool-shed-8565f
FIREBASE_STORAGE_BUCKET=my-tool-shed-8565f.firebasestorage.app
''');
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.init();
  AppLogger.info('Starting My Tool Shed initialization...');

  await loadEnvFile();

  if (AdConstants.isSupportedPlatform) {
    try {
      await MobileAds.instance.initialize();
      AppLogger.info('Mobile Ads SDK initialized');
    } catch (e, stackTrace) {
      AppLogger.error('Failed to initialize Mobile Ads SDK', e, stackTrace);
    }
  }

  try {
    await NotificationService().init();
  } catch (e, stackTrace) {
    AppLogger.error('Failed to initialize NotificationService', e, stackTrace);
  }

  try {
    final options = DefaultFirebaseOptions.currentPlatform;
    await Firebase.initializeApp(options: options);
    AppLogger.info('Firebase initialized for project: ${options.projectId}');
  } catch (e, stackTrace) {
    if (e.toString().contains('duplicate-app')) {
      AppLogger.info('Firebase already initialized, continuing...');
    } else {
      AppLogger.error('Failed to initialize Firebase', e, stackTrace);
      rethrow;
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AuthService _authService = AuthService();
  late final Stream<User?> _authStateStream = _authService.authStateChanges;
  Locale _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    _loadSavedPreferences();
  }

  Future<void> _loadSavedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString('locale');
    final savedTheme = prefs.getString('theme_mode');

    Locale? resolvedLocale;
    if (savedLocale != null) {
      final normalized = savedLocale == 'no' ? 'nb' : savedLocale;
      if (normalized != savedLocale) {
        await prefs.setString('locale', normalized);
      }
      resolvedLocale = Locale(normalized);
    }

    ThemeMode resolvedTheme = ThemeMode.system;
    if (savedTheme == 'light') {
      resolvedTheme = ThemeMode.light;
    } else if (savedTheme == 'dark') {
      resolvedTheme = ThemeMode.dark;
    }

    if (mounted) {
      setState(() {
        if (resolvedLocale != null) {
          _locale = resolvedLocale;
        }
        _themeMode = resolvedTheme;
      });
    }
  }

  Future<void> setLocale(Locale locale) async {
    final normalized =
        locale.languageCode == 'no' ? const Locale('nb') : locale;
    if (_locale == normalized) return;
    setState(() {
      _locale = normalized;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('locale', normalized.languageCode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    setState(() {
      _themeMode = mode;
    });
    final prefs = await SharedPreferences.getInstance();
    final serialized = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await prefs.setString('theme_mode', serialized);
  }

  ThemeData _buildLightTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF2E7D32),
      brightness: Brightness.light,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: scheme.onPrimary,
          fontSize: 21.0,
          fontWeight: FontWeight.bold,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
      ),
    );
  }

  ThemeData _buildDarkTheme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF4CAF50),
      brightness: Brightness.dark,
    );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surfaceContainerHigh,
        foregroundColor: scheme.onSurface,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: scheme.onSurface,
          fontSize: 21.0,
          fontWeight: FontWeight.bold,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppNavigationScope(
      currentSection: AppSection.dashboard,
      onSelectSection: (_) {},
      themeMode: _themeMode,
      onThemeModeChanged: setThemeMode,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'My Tool Shed',
        locale: _locale,
        themeMode: _themeMode,
        theme: _buildLightTheme(),
        darkTheme: _buildDarkTheme(),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: StreamBuilder<User?>(
          stream: _authStateStream,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }
            final user = snapshot.data;
            if (user != null) {
              return _AuthenticatedShell(
                user: user,
                onLocaleChanged: setLocale,
                themeMode: _themeMode,
                onThemeModeChanged: setThemeMode,
              );
            }
            return const LoginPage();
          },
        ),
      ),
    );
  }
}

class _AuthenticatedShell extends StatefulWidget {
  final User user;
  final Function(Locale) onLocaleChanged;
  final ThemeMode themeMode;
  final ValueChanged<ThemeMode> onThemeModeChanged;

  const _AuthenticatedShell({
    required this.user,
    required this.onLocaleChanged,
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  @override
  State<_AuthenticatedShell> createState() => _AuthenticatedShellState();
}

class _AuthenticatedShellState extends State<_AuthenticatedShell> {
  final CommunityService _communityService = CommunityService();
  AppSection _currentSection = AppSection.dashboard;
  String? _ensuredForUid;
  late Stream<List<BorrowRequest>> _incomingRequestsStream =
      _communityService.getIncomingBorrowRequests(widget.user.uid);

  @override
  void initState() {
    super.initState();
    _ensureProfileIfNeeded();
  }

  @override
  void didUpdateWidget(covariant _AuthenticatedShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid) {
      _currentSection = AppSection.dashboard;
      _incomingRequestsStream =
          _communityService.getIncomingBorrowRequests(widget.user.uid);
      _ensureProfileIfNeeded();
    }
  }

  void _ensureProfileIfNeeded() {
    if (_ensuredForUid == widget.user.uid) return;
    _ensuredForUid = widget.user.uid;
    _communityService.ensureCurrentUserProfile(widget.user).catchError((e) {
      AppLogger.warning('Could not auto-sync profile on startup: $e');
    });
  }

  void _selectSection(AppSection section) {
    if (_currentSection == section) return;
    setState(() {
      _currentSection = section;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AppNavigationScope(
      currentSection: _currentSection,
      onSelectSection: _selectSection,
      themeMode: widget.themeMode,
      onThemeModeChanged: widget.onThemeModeChanged,
      child: Scaffold(
        body: IndexedStack(
          index: _currentSection.index,
          children: [
            DashboardPage(onLocaleChanged: widget.onLocaleChanged),
            ToolsPage(onLocaleChanged: widget.onLocaleChanged),
            CommunityPage(onLocaleChanged: widget.onLocaleChanged),
            ProfilePage(onLocaleChanged: widget.onLocaleChanged),
          ],
        ),
        bottomNavigationBar: StreamBuilder<List<BorrowRequest>>(
          stream: _incomingRequestsStream,
          builder: (context, snapshot) {
            final pendingCount = (snapshot.data ?? const <BorrowRequest>[])
                .where((r) => r.isPending)
                .length;

            Widget communityIcon = const Icon(Icons.people_outline);
            Widget communitySelectedIcon = const Icon(Icons.people);
            if (pendingCount > 0) {
              communityIcon = Badge.count(
                count: pendingCount,
                child: communityIcon,
              );
              communitySelectedIcon = Badge.count(
                count: pendingCount,
                child: communitySelectedIcon,
              );
            }

            return NavigationBar(
              selectedIndex: _currentSection.index,
              onDestinationSelected: (idx) =>
                  _selectSection(AppSection.values[idx]),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.dashboard_outlined),
                  selectedIcon: const Icon(Icons.dashboard),
                  label: l10n.dashboard,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.handyman_outlined),
                  selectedIcon: const Icon(Icons.handyman),
                  label: l10n.allTools,
                ),
                NavigationDestination(
                  icon: communityIcon,
                  selectedIcon: communitySelectedIcon,
                  label: l10n.community,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline),
                  selectedIcon: const Icon(Icons.person),
                  label: l10n.profile,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
