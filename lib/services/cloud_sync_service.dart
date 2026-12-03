import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'storage_service.dart';

/// Service to backup and restore all local Hive data to/from Firebase Firestore.
class CloudSyncService {
  final StorageService _storage;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CloudSyncService(this._storage);

  String? get _uid => FirebaseAuth.instance.currentUser?.uid;

  static const String _lastAutoBackupKey = 'lastAutoBackupMillis';
  static const int _autoBackupIntervalDays = 7;

  /// Performs a backup if the user is signed in and 7+ days have passed
  /// since the last auto-backup. Runs silently — does not throw.
  Future<void> autoBackupIfNeeded() async {
    try {
      final uid = _uid;
      if (uid == null) {
        debugPrint('[AutoBackup] Skipped — user not signed in');
        return;
      }

      final lastMillis = _storage.settingsBox.get(_lastAutoBackupKey) as int?;
      final now = DateTime.now();

      if (lastMillis != null) {
        final lastBackup = DateTime.fromMillisecondsSinceEpoch(lastMillis);
        final daysSince = now.difference(lastBackup).inDays;
        if (daysSince < _autoBackupIntervalDays) {
          debugPrint(
            '[AutoBackup] Skipped — last backup was $daysSince day(s) ago',
          );
          return;
        }
      }

      debugPrint('[AutoBackup] Starting weekly auto-backup...');
      final counts = await backup();
      await _storage.settingsBox.put(
        _lastAutoBackupKey,
        now.millisecondsSinceEpoch,
      );
      debugPrint('[AutoBackup] Complete: $counts');
    } catch (e, st) {
      debugPrint('[AutoBackup] Failed (non-fatal): $e\n$st');
    }
  }

  /// Returns the last auto-backup time, or null if never backed up automatically.
  DateTime? get lastAutoBackupTime {
    final millis = _storage.settingsBox.get(_lastAutoBackupKey) as int?;
    if (millis == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(millis);
  }

  /// Upload all local data to Firestore under users/{uid}/
  Future<Map<String, int>> backup() async {
    final uid = _uid;
    if (uid == null) throw Exception('Not signed in');

    final userDoc = _firestore.collection('users').doc(uid);
    final counts = <String, int>{};

    Future<void> uploadList(
      String field,
      String countKey,
      List<Map<String, dynamic>> items,
    ) async {
      await userDoc.set({field: items}, SetOptions(merge: true));
      counts[countKey] = items.length;
    }

    await uploadList(
      'dayLogs',
      'dayLogs',
      _storage.dayLogsBox.values.map((d) => d.toJson()).toList(),
    );
    await uploadList(
      'workoutSessions',
      'sessions',
      _storage.sessionsBox.values.map((s) => s.toJson()).toList(),
    );
    await uploadList(
      'runLogs',
      'runLogs',
      _storage.runLogsBox.values.map((r) => r.toJson()).toList(),
    );
    await uploadList(
      'sleepLogs',
      'sleepLogs',
      _storage.sleepLogsBox.values.map((s) => s.toJson()).toList(),
    );
    await uploadList(
      'bodyMetrics',
      'bodyMetrics',
      _storage.bodyMetricsBox.values.map((m) => m.toJson()).toList(),
    );

    if (_storage.profileBox.isNotEmpty) {
      await userDoc.set({
        'profile': _storage.profileBox.values.first.toJson(),
      }, SetOptions(merge: true));
    }

    await uploadList(
      'routines',
      'routines',
      _storage.routinesBox.values.map((r) => r.toJson()).toList(),
    );
    await uploadList(
      'activityLogs',
      'activityLogs',
      _storage.activityLogsBox.values.map((a) => a.toJson()).toList(),
    );
    await uploadList(
      'achievements',
      'achievements',
      _storage.achievementsBox.values.map((a) => a.toJson()).toList(),
    );
    await uploadList(
      'coffeeLogs',
      'coffeeLogs',
      _storage.coffeeLogsBox.values.map((c) => c.toJson()).toList(),
    );

    // Store backup timestamp (remote + local auto-backup timer)
    await userDoc.set({
      'lastBackup': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await _storage.settingsBox.put(
      _lastAutoBackupKey,
      DateTime.now().millisecondsSinceEpoch,
    );

    return counts;
  }

  /// Get the timestamp of the last backup, or null.
  Future<DateTime?> getLastBackupTime() async {
    final uid = _uid;
    if (uid == null) return null;

    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;

    final data = doc.data();
    if (data == null || data['lastBackup'] == null) return null;

    return (data['lastBackup'] as Timestamp).toDate();
  }

  /// Download data from Firestore and return a summary of what was found.
  /// Does NOT overwrite local data — just returns counts for the user to confirm.
  Future<Map<String, int>?> peekCloudData() async {
    final uid = _uid;
    if (uid == null) return null;

    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    final data = doc.data();
    if (data == null) return null;

    return {
      'dayLogs': (data['dayLogs'] as List?)?.length ?? 0,
      'sessions': (data['workoutSessions'] as List?)?.length ?? 0,
      'runLogs': (data['runLogs'] as List?)?.length ?? 0,
      'sleepLogs': (data['sleepLogs'] as List?)?.length ?? 0,
      'bodyMetrics': (data['bodyMetrics'] as List?)?.length ?? 0,
      'routines': (data['routines'] as List?)?.length ?? 0,
      'activityLogs': (data['activityLogs'] as List?)?.length ?? 0,
      'achievements': (data['achievements'] as List?)?.length ?? 0,
      'coffeeLogs': (data['coffeeLogs'] as List?)?.length ?? 0,
    };
  }
}
