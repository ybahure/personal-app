import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/achievement.dart';
import '../models/activity_log.dart';
import '../models/body_metrics.dart';
import '../models/coffee_log.dart';
import '../models/day_log.dart';
import '../models/run_log.dart';
import '../models/sleep_log.dart';
import '../models/user_profile.dart';
import '../models/workout_routine.dart';
import '../models/workout_session.dart';
import 'storage_service.dart';

/// Service to export all Hive data as JSON and import it back.
class DataExportService {
  final StorageService _storage;

  DataExportService(this._storage);

  /// Export all data as a JSON string.
  String exportToJson() {
    final data = <String, dynamic>{
      'exportDate': DateTime.now().toIso8601String(),
      'version': 1,
      'dayLogs': _storage.dayLogsBox.values.map((d) => d.toJson()).toList(),
      'workoutSessions':
          _storage.sessionsBox.values.map((s) => s.toJson()).toList(),
      'runLogs': _storage.runLogsBox.values.map((r) => r.toJson()).toList(),
      'sleepLogs': _storage.sleepLogsBox.values.map((s) => s.toJson()).toList(),
      'bodyMetrics':
          _storage.bodyMetricsBox.values.map((m) => m.toJson()).toList(),
      'profile': _storage.profileBox.isNotEmpty
          ? _storage.profileBox.values.first.toJson()
          : null,
      'routines': _storage.routinesBox.values.map((r) => r.toJson()).toList(),
      'activityLogs':
          _storage.activityLogsBox.values.map((a) => a.toJson()).toList(),
      'achievements':
          _storage.achievementsBox.values.map((a) => a.toJson()).toList(),
      'coffeeLogs':
          _storage.coffeeLogsBox.values.map((c) => c.toJson()).toList(),
    };

    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Export data to a JSON file and share it.
  Future<void> exportAndShare() async {
    final json = exportToJson();
    final dir = await getTemporaryDirectory();
    final timestamp = DateTime.now()
        .toIso8601String()
        .replaceAll(':', '-')
        .split('.')
        .first;
    final file = File('${dir.path}/fitprint_backup_$timestamp.json');
    await file.writeAsString(json);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'FitPrint Backup',
        text: 'My FitPrint data backup',
      ),
    );
  }

  /// Import data from a JSON string into Hive storage.
  /// Returns a summary map of imported counts.
  Future<Map<String, int>> importFromJson(String jsonStr) async {
    final data = json.decode(jsonStr) as Map<String, dynamic>;
    final counts = <String, int>{};

    await _importCollection<DayLog>(
      data['dayLogs'] as List?,
      _storage.dayLogsBox,
      counts,
      'dayLogs',
      DayLog.fromJson,
      (d) => d.id,
    );
    await _importCollection<WorkoutSession>(
      data['workoutSessions'] as List?,
      _storage.sessionsBox,
      counts,
      'workoutSessions',
      WorkoutSession.fromJson,
      (s) => s.id,
    );
    await _importCollection<RunLog>(
      data['runLogs'] as List?,
      _storage.runLogsBox,
      counts,
      'runLogs',
      RunLog.fromJson,
      (r) => r.id,
    );
    await _importCollection<SleepLog>(
      data['sleepLogs'] as List?,
      _storage.sleepLogsBox,
      counts,
      'sleepLogs',
      SleepLog.fromJson,
      (s) => s.id,
    );
    await _importCollection<BodyMetrics>(
      data['bodyMetrics'] as List?,
      _storage.bodyMetricsBox,
      counts,
      'bodyMetrics',
      BodyMetrics.fromJson,
      (m) => m.id,
    );
    await _importCollection<WorkoutRoutine>(
      data['routines'] as List?,
      _storage.routinesBox,
      counts,
      'routines',
      WorkoutRoutine.fromJson,
      (r) => r.id,
    );

    final profileData = data['profile'] as Map?;
    if (profileData != null) {
      final p = UserProfile.fromJson(Map<String, dynamic>.from(profileData));
      await _storage.profileBox.put('current', p);
    }

    final activityLogsList = data['activityLogs'] as List?;
    if (activityLogsList != null) {
      var imported = 0;
      for (final item in activityLogsList) {
        final al = ActivityLog.fromJson(Map<String, dynamic>.from(item as Map));
        if (al != null) {
          await _storage.activityLogsBox.put(al.id, al);
          imported++;
        }
      }
      counts['activityLogs'] = imported;
    }

    await _importCollection<Achievement>(
      data['achievements'] as List?,
      _storage.achievementsBox,
      counts,
      'achievements',
      Achievement.fromJson,
      (a) => a.id,
    );
    await _importCollection<CoffeeLog>(
      data['coffeeLogs'] as List?,
      _storage.coffeeLogsBox,
      counts,
      'coffeeLogs',
      CoffeeLog.fromJson,
      (c) => c.id,
    );

    return counts;
  }

  Future<void> _importCollection<T>(
    List? items,
    Box<T> box,
    Map<String, int> counts,
    String key,
    T Function(Map<String, dynamic>) fromJson,
    String Function(T) getId,
  ) async {
    if (items == null) return;
    for (final item in items) {
      final obj = fromJson(Map<String, dynamic>.from(item as Map));
      await box.put(getId(obj), obj);
    }
    counts[key] = items.length;
  }

  /// Import data from a user-selected JSON file.
  /// Returns a summary map of counts or null if cancelled/failed.
  Future<Map<String, int>?> importFromFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result == null || result.files.single.path == null) return null;

    final file = File(result.files.single.path!);
    final jsonStr = await file.readAsString();
    return importFromJson(jsonStr);
  }
}
