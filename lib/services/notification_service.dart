import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/utils/date_formatter.dart';
import 'package:my_tool_shed/utils/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for managing in-app notifications for tool return reminders.
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  static const String _reminderPrefix = 'reminder_';
  SharedPreferences? _prefs;

  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      AppLogger.info('NotificationService initialized');
    } catch (e) {
      AppLogger.error('Failed to initialize NotificationService', e);
    }
  }

  Future<void> scheduleReturnReminder(Tool tool) async {
    if (_prefs == null) await init();
    if (tool.returnDate == null || tool.id.isEmpty) return;

    try {
      final key = '$_reminderPrefix${tool.id}';
      await _prefs?.setString(key, tool.returnDate!.toIso8601String());
      AppLogger.info('Scheduled return reminder for tool: ${tool.name}');
    } catch (e) {
      AppLogger.error('Failed to schedule reminder for tool: ${tool.name}', e);
    }
  }

  Future<void> cancelToolNotifications(Tool tool) async {
    if (_prefs == null) await init();
    if (tool.id.isEmpty) return;

    try {
      final key = '$_reminderPrefix${tool.id}';
      await _prefs?.remove(key);
      AppLogger.info('Cancelled reminder for tool: ${tool.name}');
    } catch (e) {
      AppLogger.error('Failed to cancel reminder for tool: ${tool.name}', e);
    }
  }

  /// Get all tools with pending return reminders that are due within 3 calendar days or overdue.
  Future<List<(String, DateTime)>> getDueReminders() async {
    if (_prefs == null) await init();

    final List<(String, DateTime)> dueReminders = [];
    final keys = _prefs?.getKeys() ?? <String>{};

    for (final key in keys) {
      if (!key.startsWith(_reminderPrefix)) continue;
      final toolId = key.substring(_reminderPrefix.length);
      final dateStr = _prefs?.getString(key);
      if (dateStr == null) continue;

      final returnDate = DateTime.tryParse(dateStr);
      if (returnDate == null) continue;

      final daysUntilDue = DateFormatter.daysUntilDue(returnDate);
      if (daysUntilDue <= 3) {
        dueReminders.add((toolId, returnDate));
      }
    }

    return dueReminders;
  }
}
