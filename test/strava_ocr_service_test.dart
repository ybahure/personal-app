import 'package:flutter_test/flutter_test.dart';
import 'package:fitprint/services/strava_ocr_service.dart';

void main() {
  final service = StravaOcrService();

  group('StravaOcrService.parseStravaText', () {
    test('extracts distance, duration, elevation, and date with separate-line labels', () {
      const ocrText = '''
Morning Run
Dec 3, 2026
5.02 km
Distance
5:41 /km
Avg Pace
28:34
Moving Time
Elev Gain
125 m
''';
      final result = service.parseStravaText(ocrText);
      expect(result, isNotNull);
      expect(result!.distanceKm, closeTo(5.02, 0.001));
      expect(result.durationSeconds, 28 * 60 + 34);
      expect(result.elevationGain, 125);
      expect(result.date, DateTime(2026, 12, 3));
    });

    test('extracts Xm Ys / Xh Ym duration and comma-formatted elevation', () {
      const ocrText = '''
Long Run
10.5 km
1h 05m 12s
1,250 m
''';
      final result = service.parseStravaText(ocrText);
      expect(result, isNotNull);
      expect(result!.distanceKm, closeTo(10.5, 0.001));
      expect(result.durationSeconds, 3600 + 5 * 60 + 12);
      expect(result.elevationGain, 1250);
    });

    test('ignores status bar clock on line 0 and pace lines when finding MM:SS duration', () {
      const ocrText = '''
09:41
5.00 km
5:30 /km
27:30
''';
      final result = service.parseStravaText(ocrText);
      expect(result, isNotNull);
      expect(result!.distanceKm, closeTo(5.0, 0.001));
      expect(result.durationSeconds, 27 * 60 + 30);
    });
  });
}
