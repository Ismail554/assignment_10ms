import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'app_providers.g.dart';

class DebugFlags {
  const DebugFlags({this.failNextLoad = false, this.failNextSave = false, this.forceEmpty = false});

  final bool failNextLoad;
  final bool failNextSave;
  final bool forceEmpty;

  DebugFlags copyWith({bool? failNextLoad, bool? failNextSave, bool? forceEmpty}) {
    return DebugFlags(
      failNextLoad: failNextLoad ?? this.failNextLoad,
      failNextSave: failNextSave ?? this.failNextSave,
      forceEmpty: forceEmpty ?? this.forceEmpty,
    );
  }
}

@Riverpod(keepAlive: true)
SharedPreferences sharedPreferences(Ref ref) {
  throw UnimplementedError('Override sharedPreferencesProvider in ProviderScope');
}

@Riverpod(keepAlive: true)
class ThemeModeController extends _$ThemeModeController {
  static const String _key = 'theme_mode';

  @override
  ThemeMode build() {
    final saved = ref.watch(sharedPreferencesProvider).getString(_key);
    return saved == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = mode;
    await ref.read(sharedPreferencesProvider).setString(_key, mode == ThemeMode.dark ? 'dark' : 'light');
  }
}

@Riverpod(keepAlive: true)
class MockDebug extends _$MockDebug {
  @override
  DebugFlags build() => const DebugFlags();

  void toggleFailNextLoad() => state = state.copyWith(failNextLoad: !state.failNextLoad);
  void toggleFailNextSave() => state = state.copyWith(failNextSave: !state.failNextSave);
  void toggleForceEmpty() => state = state.copyWith(forceEmpty: !state.forceEmpty);

  bool consumeFailNextLoad() {
    if (!state.failNextLoad) return false;
    state = state.copyWith(failNextLoad: false);
    return true;
  }

  bool consumeFailNextSave() {
    if (!state.failNextSave) return false;
    state = state.copyWith(failNextSave: false);
    return true;
  }
}
