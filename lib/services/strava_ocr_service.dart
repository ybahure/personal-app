import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/run_log.dart';
import 'package:uuid/uuid.dart';

class StravaOcrService {
  static const _uuid = Uuid();

  /// Process a Strava screenshot and extract run data
  Future<RunLog?> processStravaScreenshot(File imageFile) async {
    final textRecognizer = TextRecognizer();
    try {
      final inputImage = InputImage.fromFile(imageFile);
      final recognizedText = await textRecognizer.processImage(inputImage);
      return parseStravaText(recognizedText.text);
    } catch (e) {
      return null;
    } finally {
      textRecognizer.close();
    }
  }

  /// Parse extracted text from Strava screenshot
  @visibleForTesting
  RunLog? parseStravaText(String text) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();

    double? distance;
    int? durationSeconds;
    double? elevation;
    DateTime? parsedDate;

    int? fallbackMmSsSeconds;

    bool isPaceLine(String lower) =>
        lower.contains('/km') ||
        lower.contains('/mi') ||
        lower.contains('pace');

    bool hasTimeLabel(String lower) =>
        lower.contains('time') ||
        lower.contains('duration') ||
        lower.contains('elapsed') ||
        lower.contains('moving');

    bool hasElevLabel(String lower) =>
        lower.contains('elev') || lower.contains('gain');

    for (int i = 0; i < lines.length; i++) {
      final line = lines[i];
      final lowerLine = line.toLowerCase();
      final prevLower = i > 0 ? lines[i - 1].toLowerCase() : '';
      final nextLower = i + 1 < lines.length ? lines[i + 1].toLowerCase() : '';

      // Parse date (e.g., "Today", "Yesterday", "Dec 3, 2026", "3 Dec 2026")
      parsedDate ??= _tryParseDate(line);

      // Parse distance (e.g., "5.02 km", "5 km", or "5.02" near "km"/"distance")
      if (distance == null && !isPaceLine(lowerLine)) {
        final distanceMatch = RegExp(
          r'(\d+(?:[.,]\d+)?)\s*km\b',
          caseSensitive: false,
        ).firstMatch(line);
        if (distanceMatch != null) {
          distance = double.tryParse(
            distanceMatch.group(1)!.replaceAll(',', '.'),
          );
        } else {
          final numMatch = RegExp(r'^(\d+(?:[.,]\d+)?)$').firstMatch(line);
          if (numMatch != null &&
              ((nextLower.contains('km') && !isPaceLine(nextLower)) ||
                  nextLower.contains('distance') ||
                  prevLower.contains('distance'))) {
            distance = double.tryParse(
              numMatch.group(1)!.replaceAll(',', '.'),
            );
          }
        }
      }

      // Parse duration
      if (durationSeconds == null &&
          !isPaceLine(lowerLine) &&
          !isPaceLine(nextLower)) {
        // 1. H:MM:SS (e.g. "1:02:15")
        final hmsMatch = RegExp(
          r'\b(\d{1,2}):(\d{2}):(\d{2})\b',
        ).firstMatch(line);
        if (hmsMatch != null) {
          durationSeconds =
              int.parse(hmsMatch.group(1)!) * 3600 +
              int.parse(hmsMatch.group(2)!) * 60 +
              int.parse(hmsMatch.group(3)!);
        } else {
          // 2. Xh Ym Zs / Xh Ym / Xm Ys (e.g. "28m 34s", "1h 05m")
          final hmMatch = RegExp(
            r'\b(\d+)\s*h(?:\s*(\d+)\s*m)?(?:\s*(\d+)\s*s)?\b',
            caseSensitive: false,
          ).firstMatch(line);
          final msMatch = RegExp(
            r'\b(\d+)\s*m\s*(\d+)\s*s\b',
            caseSensitive: false,
          ).firstMatch(line);
          if (hmMatch != null && !lowerLine.contains('km/h')) {
            final h = int.parse(hmMatch.group(1)!);
            final m = int.tryParse(hmMatch.group(2) ?? '0') ?? 0;
            final s = int.tryParse(hmMatch.group(3) ?? '0') ?? 0;
            durationSeconds = h * 3600 + m * 60 + s;
          } else if (msMatch != null) {
            final m = int.parse(msMatch.group(1)!);
            final s = int.parse(msMatch.group(2)!);
            durationSeconds = m * 60 + s;
          } else {
            // 3. MM:SS (e.g. "28:34")
            final shortDuration = RegExp(
              r'\b(\d{1,3}):(\d{2})\b',
            ).firstMatch(line);
            if (shortDuration != null &&
                !lowerLine.contains('am') &&
                !lowerLine.contains('pm')) {
              final mins = int.parse(shortDuration.group(1)!);
              final secs = int.parse(shortDuration.group(2)!);
              if (secs < 60) {
                final candidate = mins * 60 + secs;
                if (hasTimeLabel(lowerLine) ||
                    hasTimeLabel(prevLower) ||
                    hasTimeLabel(nextLower)) {
                  durationSeconds = candidate;
                } else if (i > 0) {
                  // Save as fallback (skip line 0 to avoid phone status bar clock)
                  fallbackMmSsSeconds ??= candidate;
                }
              }
            }
          }
        }
      }

      // Parse elevation (e.g. "125 m" on same line or adjacent to "Elev Gain")
      if (elevation == null &&
          !lowerLine.contains('km') &&
          !isPaceLine(lowerLine)) {
        final nearElevLabel =
            hasElevLabel(lowerLine) ||
            hasElevLabel(prevLower) ||
            hasElevLabel(nextLower);
        if (nearElevLabel) {
          final elevMatch = RegExp(
            r'([\d,]+(?:\.\d+)?)\s*(?:m\b)?',
            caseSensitive: false,
          ).firstMatch(line);
          if (elevMatch != null) {
            elevation = double.tryParse(
              elevMatch.group(1)!.replaceAll(',', ''),
            );
          }
        } else {
          final standaloneMeters = RegExp(
            r'^([\d,]+(?:\.\d+)?)\s*m$',
            caseSensitive: false,
          ).firstMatch(line);
          if (standaloneMeters != null) {
            elevation = double.tryParse(
              standaloneMeters.group(1)!.replaceAll(',', ''),
            );
          }
        }
      }
    }

    durationSeconds ??= fallbackMmSsSeconds;

    // Need at least distance to create a log
    if (distance == null) return null;

    return RunLog(
      id: _uuid.v4(),
      date: parsedDate ?? DateTime.now(),
      distanceKm: distance,
      durationSeconds: durationSeconds ?? 0,
      elevationGain: elevation,
      source: 'strava',
    );
  }

  DateTime? _tryParseDate(String line) {
    final lower = line.toLowerCase();
    final now = DateTime.now();
    if (lower.startsWith('today')) {
      return DateTime(now.year, now.month, now.day);
    }
    if (lower.startsWith('yesterday')) {
      final y = now.subtract(const Duration(days: 1));
      return DateTime(y.year, y.month, y.day);
    }

    const months = {
      'jan': 1,
      'january': 1,
      'feb': 2,
      'february': 2,
      'mar': 3,
      'march': 3,
      'apr': 4,
      'april': 4,
      'may': 5,
      'jun': 6,
      'june': 6,
      'jul': 7,
      'july': 7,
      'aug': 8,
      'august': 8,
      'sep': 9,
      'sept': 9,
      'september': 9,
      'oct': 10,
      'october': 10,
      'nov': 11,
      'november': 11,
      'dec': 12,
      'december': 12,
    };

    // "Dec 3, 2026" or "December 3, 2026"
    final mdy = RegExp(
      r'\b([A-Za-z]+)\s+(\d{1,2}),?\s+(\d{4})\b',
    ).firstMatch(line);
    if (mdy != null) {
      final month = months[mdy.group(1)!.toLowerCase()];
      final day = int.tryParse(mdy.group(2)!);
      final year = int.tryParse(mdy.group(3)!);
      if (month != null && day != null && year != null) {
        return DateTime(year, month, day);
      }
    }

    // "3 Dec 2026"
    final dmy = RegExp(
      r'\b(\d{1,2})\s+([A-Za-z]+)\s+(\d{4})\b',
    ).firstMatch(line);
    if (dmy != null) {
      final day = int.tryParse(dmy.group(1)!);
      final month = months[dmy.group(2)!.toLowerCase()];
      final year = int.tryParse(dmy.group(3)!);
      if (month != null && day != null && year != null) {
        return DateTime(year, month, day);
      }
    }

    return null;
  }
}
