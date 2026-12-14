import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:fitprint/core/theme/app_colors.dart';
import 'package:fitprint/providers/theme_provider.dart';
import 'package:fitprint/services/storage_service.dart';

void main() {
  group('ThemeProvider accent & dark-first defaults', () {
    late Directory tempDir;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('fitprint_theme_test_');
      Hive.init(tempDir.path);
      final settingsBox = await Hive.openBox('settings_theme_test');
      StorageService.instance = StorageService()..settingsBox = settingsBox;
    });

    tearDown(() async {
      await Hive.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('defaults to dark mode and Electric Lime accent, and persists changes', () async {
      final provider = ThemeProvider(StorageService.instance);
      expect(provider.isDarkMode, isTrue);
      expect(
        provider.accentColor.toARGB32(),
        AppColors.accentPresets.first.color.toARGB32(),
      );

      final blazeOrange = AppColors.accentPresets[2].color;
      await provider.setAccentColor(blazeOrange);
      await provider.toggleTheme();

      final reloaded = ThemeProvider(StorageService.instance);
      expect(reloaded.isDarkMode, isFalse);
      expect(reloaded.accentColor.toARGB32(), blazeOrange.toARGB32());
    });
  });
}
