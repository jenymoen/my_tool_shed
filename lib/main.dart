import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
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

  // Initialize Mobile Ads SDK only on supported mobile platforms (Android & iOS)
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

  @override
  void initState() {
    super.initState();
    _loadSavedLocale();
  }

  Future<void> _loadSavedLocale() async {
    final prefs = await SharedPreferences.getInstance();
    final savedLocale = prefs.getString('locale');
    if (savedLocale != null && mounted) {
      // Migrate legacy 'no' preference to 'nb'
      final normalized = savedLocale == 'no' ? 'nb' : savedLocale;
      if (normalized != savedLocale) {
        await prefs.setString('locale', normalized);
      }
      setState(() {
        _locale = Locale(normalized);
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

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Tool Shed',
      locale: _locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green,
          primary: Colors.green.shade700,
        ),
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: Colors.green.shade700,
          foregroundColor: Colors.white,
          centerTitle: true,
          titleTextStyle: const TextStyle(
            color: Colors.white,
            fontSize: 22.0,
            fontWeight: FontWeight.bold,
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: Colors.green.shade700,
          foregroundColor: Colors.white,
        ),
      ),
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
            );
          }
          return const LoginPage();
        },
      ),
    );
  }
}

class _AuthenticatedShell extends StatefulWidget {
  final User user;
  final Function(Locale) onLocaleChanged;

  const _AuthenticatedShell({
    required this.user,
    required this.onLocaleChanged,
  });

  @override
  State<_AuthenticatedShell> createState() => _AuthenticatedShellState();
}

class _AuthenticatedShellState extends State<_AuthenticatedShell> {
  AppSection _currentSection = AppSection.dashboard;
  String? _ensuredForUid;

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
      _ensureProfileIfNeeded();
    }
  }

  void _ensureProfileIfNeeded() {
    if (_ensuredForUid == widget.user.uid) return;
    _ensuredForUid = widget.user.uid;
    CommunityService().ensureCurrentUserProfile(widget.user).catchError((e) {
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
    Widget activePage;
    switch (_currentSection) {
      case AppSection.dashboard:
        activePage = DashboardPage(onLocaleChanged: widget.onLocaleChanged);
        break;
      case AppSection.tools:
        activePage = ToolsPage(onLocaleChanged: widget.onLocaleChanged);
        break;
      case AppSection.community:
        activePage = CommunityPage(onLocaleChanged: widget.onLocaleChanged);
        break;
      case AppSection.profile:
        activePage = ProfilePage(onLocaleChanged: widget.onLocaleChanged);
        break;
    }

    return AppNavigationScope(
      currentSection: _currentSection,
      onSelectSection: _selectSection,
      child: activePage,
    );
  }
}
