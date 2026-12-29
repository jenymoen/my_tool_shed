import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/services/notification_service.dart';
import 'package:my_tool_shed/utils/ad_constants.dart';
import 'package:my_tool_shed/utils/date_formatter.dart';
import 'package:my_tool_shed/widgets/app_navigation_scope.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('DateFormatter', () {
    test('formats dates as dd/MM/yyyy and handles null', () {
      expect(DateFormatter.format(DateTime(2026, 12, 5)), '05/12/2026');
      expect(DateFormatter.formatNullable(null), '');
    });

    test('daysUntilDue compares exact calendar dates regardless of time of day or DST',
        () {
      // Reference: afternoon 15:30 on Dec 28
      final reference = DateTime(2026, 12, 28, 15, 30);

      // Due earlier today at midnight -> still due TODAY (0), not overdue
      expect(
        DateFormatter.daysUntilDue(DateTime(2026, 12, 28, 0, 0), reference),
        0,
      );

      // Due yesterday late at night -> overdue by 1 day (-1)
      expect(
        DateFormatter.daysUntilDue(DateTime(2026, 12, 27, 23, 59), reference),
        -1,
      );

      // Due tomorrow morning -> due in 1 day (+1), not 0
      expect(
        DateFormatter.daysUntilDue(DateTime(2026, 12, 29, 8, 0), reference),
        1,
      );

      // Across spring DST transition (March 28 -> March 30 = 2 calendar days)
      expect(
        DateFormatter.daysUntilDue(
          DateTime(2026, 3, 30),
          DateTime(2026, 3, 28),
        ),
        2,
      );
    });
  });

  group('NotificationService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({
        'reminder_corrupt': 'not-a-valid-date',
      });
    });

    test('schedules, filters due reminders, ignores corrupt keys, and cancels',
        () async {
      final service = NotificationService();
      await service.init();

      final now = DateTime.now();
      final dueTomorrowTool = Tool(
        id: 'tool-due-soon',
        name: 'Drill',
        ownerId: 'u1',
        ownerName: 'Jens',
        isBorrowed: true,
        returnDate: now.add(const Duration(days: 1)),
      );
      final dueFarFutureTool = Tool(
        id: 'tool-far',
        name: 'Stige',
        ownerId: 'u1',
        ownerName: 'Jens',
        isBorrowed: true,
        returnDate: now.add(const Duration(days: 14)),
      );

      await service.scheduleReturnReminder(dueTomorrowTool);
      await service.scheduleReturnReminder(dueFarFutureTool);

      final dueList = await service.getDueReminders();
      expect(dueList.map((e) => e.$1), contains('tool-due-soon'));
      expect(dueList.map((e) => e.$1), isNot(contains('tool-far')));

      await service.cancelToolNotifications(dueTomorrowTool);
      final afterCancel = await service.getDueReminders();
      expect(afterCancel.map((e) => e.$1), isNot(contains('tool-due-soon')));
    });
  });

  group('AdConstants', () {
    test('returns test ID in debug mode and production ID in release mode', () {
      const prodId = AdConstants.dashboardBannerAdUnitId;
      expect(
        AdConstants.getAdUnitId(prodId, isDebug: true),
        AdConstants.testBannerAdUnitIdAndroid,
      );
      expect(
        AdConstants.getAdUnitId(prodId, isDebug: false),
        prodId,
      );
    });
  });

  group('AppLocalizations (en, nb, es, fr)', () {
    testWidgets('loads Norwegian (nb) translations and plural rules accurately',
        (tester) async {
      late AppLocalizations capturedL10n;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('nb'),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: Builder(
            builder: (context) {
              capturedL10n = AppLocalizations.of(context)!;
              return Text(capturedL10n.appTitle);
            },
          ),
        ),
      );

      expect(find.text('Mitt Verktøyskur'), findsOneWidget);
      expect(capturedL10n.allTools, 'Alle verktøy');
      expect(capturedL10n.themeDark, 'Mørk modus');
      expect(capturedL10n.deleteAccount, 'Slett konto');
      expect(capturedL10n.requestsTab, 'Forespørsler');
      expect(capturedL10n.days(0), 'i dag');
      expect(capturedL10n.days(1), '1 dag');
      expect(capturedL10n.days(4), '4 dager');
      expect(AppLocalizations.supportedLocales.length, 4);
    });
  });

  group('AppNavigationScope', () {
    testWidgets('propagates active section and ThemeMode updates',
        (tester) async {
      AppSection selected = AppSection.dashboard;
      ThemeMode mode = ThemeMode.system;

      await tester.pumpWidget(
        StatefulBuilder(
          builder: (context, setState) {
            return AppNavigationScope(
              currentSection: selected,
              onSelectSection: (s) => setState(() => selected = s),
              themeMode: mode,
              onThemeModeChanged: (m) => setState(() => mode = m),
              child: MaterialApp(
                home: Builder(
                  builder: (innerContext) {
                    final scope = AppNavigationScope.maybeOf(innerContext)!;
                    return Column(
                      children: [
                        Text('section:${scope.currentSection.name}'),
                        Text('theme:${scope.themeMode.name}'),
                        ElevatedButton(
                          onPressed: () {
                            scope.onSelectSection(AppSection.tools);
                            scope.onThemeModeChanged(ThemeMode.dark);
                          },
                          child: const Text('switch'),
                        ),
                      ],
                    );
                  },
                ),
              ),
            );
          },
        ),
      );

      expect(find.text('section:dashboard'), findsOneWidget);
      expect(find.text('theme:system'), findsOneWidget);

      await tester.tap(find.text('switch'));
      await tester.pump();

      expect(find.text('section:tools'), findsOneWidget);
      expect(find.text('theme:dark'), findsOneWidget);
    });
  });
}
