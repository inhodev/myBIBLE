import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'settings_provider.g.dart';

@Riverpod(keepAlive: true)
class Settings extends _$Settings {
  @override
  FutureOr<AppSettings> build() async {
    final prefs = await SharedPreferences.getInstance();
    return AppSettings(
      fontSize: prefs.getDouble('fontSize') ?? 16.0,
      fontFamily: prefs.getString('fontFamily') ?? 'Noto Serif KR',
      themeModeIndex: prefs.getInt('themeModeIndex') ?? 0, // 0: System, 1: Light, 2: Dark, 3: Sepia
    );
  }

  Future<void> setFontSize(double size) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('fontSize', size);
    state = AsyncData(state.value!.copyWith(fontSize: size));
  }

  Future<void> setFontFamily(String family) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fontFamily', family);
    state = AsyncData(state.value!.copyWith(fontFamily: family));
  }

  Future<void> setThemeMode(int index) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('themeModeIndex', index);
    state = AsyncData(state.value!.copyWith(themeModeIndex: index));
  }
}

class AppSettings {
  final double fontSize;
  final String fontFamily;
  final int themeModeIndex;

  AppSettings({
    required this.fontSize,
    required this.fontFamily,
    required this.themeModeIndex,
  });

  AppSettings copyWith({
    double? fontSize,
    String? fontFamily,
    int? themeModeIndex,
  }) {
    return AppSettings(
      fontSize: fontSize ?? this.fontSize,
      fontFamily: fontFamily ?? this.fontFamily,
      themeModeIndex: themeModeIndex ?? this.themeModeIndex,
    );
  }
}
