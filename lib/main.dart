import 'package:assignment/app/app.dart';
import 'package:assignment/core/app_providers.dart';
import 'package:assignment/features/notices/data/notice_repository_impl.dart';
import 'package:assignment/features/notices/domain/notice.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          noticeRepositoryProvider.overrideWith(
            (ref) =>
                NoticeRepositoryImpl(dio: ref.watch(noticesDioProvider), adapter: ref.watch(mockNoticeAdapterProvider)),
          ),
        ],
        child: const MyApp(),
      ),
    ),
  );
}
