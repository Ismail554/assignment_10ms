import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:assignment/app/app.dart';
import 'package:assignment/core/app_providers.dart';
import 'package:assignment/features/notices/data/mock_notice_adapter.dart';
import 'package:assignment/features/notices/data/notice_repository_impl.dart';
import 'package:assignment/features/notices/domain/notice.dart';
import 'package:assignment/features/notices/presentation/notices_view.dart';
import 'package:assignment/features/notices/presentation/notices_view_model.dart';
import 'package:assignment/features/notices/presentation/widgets/notice_states.dart';
import 'package:assignment/features/splash/presentation/splash_view.dart';
import 'package:assignment/features/splash/presentation/widgets/animated_ms_logo.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestLoader extends AssetLoader {
  const _TestLoader(this.locales);
  final Map<String, Map<String, dynamic>> locales;

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async => locales[locale.languageCode];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  final mockJson = File('assets/mock/notices.json').readAsStringSync();
  final enJson = jsonDecode(File('assets/translations/en.json').readAsStringSync()) as Map<String, dynamic>;
  final bnJson = jsonDecode(File('assets/translations/bn.json').readAsStringSync()) as Map<String, dynamic>;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<ProviderContainer> pumpApp(
    WidgetTester tester, {
    Duration splashDuration = const Duration(milliseconds: 40),
    Duration loadDelay = Duration.zero,
    bool settleAfterPump = true,
    Map<String, Object> initialPrefs = const {},
    bool disableAnimations = false,
  }) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    if (disableAnimations) {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    }

    SharedPreferences.setMockInitialValues(initialPrefs);
    final prefs = await SharedPreferences.getInstance();
    final container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        mockNoticeAdapterProvider.overrideWith((ref) {
          final debug = ref.read(mockDebugProvider.notifier);
          return MockNoticeAdapter(
            prefs: prefs,
            shouldFailLoad: debug.consumeFailNextLoad,
            shouldFailSave: debug.consumeFailNextSave,
            shouldForceEmpty: () => ref.read(mockDebugProvider).forceEmpty,
            loadDelay: loadDelay,
            saveDelay: Duration.zero,
            checkRealConnectivity: false,
            loadAssetJson: () async => mockJson,
          );
        }),
        noticeRepositoryProvider.overrideWith(
          (ref) =>
              NoticeRepositoryImpl(dio: ref.watch(noticesDioProvider), adapter: ref.watch(mockNoticeAdapterProvider)),
        ),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('bn')],
        path: 'assets/translations',
        startLocale: const Locale('en'),
        saveLocale: false,
        assetLoader: _TestLoader({'en': enJson, 'bn': bnJson}),
        child: UncontrolledProviderScope(
          container: container,
          child: MyApp(splashDuration: splashDuration),
        ),
      ),
    );
    if (settleAfterPump) {
      await settle(tester);
    } else {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    }
    return container;
  }

  testWidgets('splash screen animates ms_logo.png and smoothly transitions to NoticesView', (tester) async {
    await pumpApp(tester, splashDuration: const Duration(milliseconds: 800), settleAfterPump: false);

    expect(find.byType(SplashView), findsOneWidget);
    expect(find.byType(AnimatedMsLogo), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (w) => w is Image && w.image is AssetImage && (w.image as AssetImage).assetName == 'assets/images/ms_logo.png',
      ),
      findsAtLeastNWidgets(1),
    );
    expect(find.text('10 Minutes School'), findsOneWidget);
    expect(find.byType(NoticesView), findsNothing);

    // Advance past splash hold and transition into NoticesView.
    await tester.pump(const Duration(milliseconds: 850));
    await tester.pumpAndSettle();

    expect(find.byType(SplashView), findsNothing);
    expect(find.byType(NoticesView), findsOneWidget);
    expect(find.text('Notices'), findsOneWidget);
  });

  testWidgets('splash screen adapts to dark mode and respects reduced motion', (tester) async {
    await pumpApp(
      tester,
      splashDuration: const Duration(milliseconds: 200),
      settleAfterPump: false,
      initialPrefs: const {'theme_mode': 'dark'},
      disableAnimations: true,
    );

    expect(find.byType(SplashView), findsOneWidget);
    expect(find.descendant(of: find.byType(AnimatedMsLogo), matching: find.byType(ColorFiltered)), findsWidgets);

    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();

    expect(find.byType(SplashView), findsNothing);
    expect(find.byType(NoticesView), findsOneWidget);
  });

  testWidgets('displays notices, unread badge, and expands in place on tap', (tester) async {
    await pumpApp(tester);
    expect(find.text('Notices'), findsOneWidget);
    expect(find.text('New'), findsNWidgets(5));
    await tap(tester, 'Class rescheduled');
    expect(find.textContaining("Tomorrow's Math class moves from 4 PM to 5 PM."), findsOneWidget);
    expect(find.text('New'), findsNWidgets(4));
  });

  testWidgets('Unread filter and Mark all read show caught up empty state', (tester) async {
    await pumpApp(tester);
    await tap(tester, 'Unread');
    expect(find.text('Holiday notice'), findsNothing);
    await tap(tester, 'Mark all read');
    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('failed save rolls back to unread and snackbar Retry succeeds', (tester) async {
    final container = await pumpApp(tester);
    container.read(mockDebugProvider.notifier).toggleFailNextSave();
    await tap(tester, 'Class rescheduled');
    expect(find.text('New'), findsNWidgets(5));
    expect(find.text("Couldn't mark as read"), findsOneWidget);
    await tap(tester, 'RETRY');
    expect(find.text('New'), findsNWidgets(4));
  });

  testWidgets('failed load shows error view and Retry recovers', (tester) async {
    final container = await pumpApp(tester);
    container.read(mockDebugProvider.notifier).toggleFailNextLoad();
    unawaited(container.read(noticesViewModelProvider.notifier).retryLoad());
    await settle(tester);
    expect(find.text("Couldn't load notices"), findsOneWidget);
    await tap(tester, 'Retry');
    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets('swipe right marks unread notice read with Undo restoring unread', (tester) async {
    await pumpApp(tester);
    expect(find.text('New'), findsNWidgets(5));
    await tester.drag(find.text('Class rescheduled'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsNWidgets(4));
    expect(find.text('Marked as read'), findsOneWidget);
    await tap(tester, 'UNDO');
    expect(find.text('New'), findsNWidgets(5));
  });

  testWidgets('swipe left on read notice marks unread, and failed save rolls back with Retry', (tester) async {
    final container = await pumpApp(tester);
    container.read(mockDebugProvider.notifier).toggleFailNextSave();
    await tester.drag(find.text('Holiday notice'), const Offset(-300, 0));
    await tester.pumpAndSettle();
    expect(find.text('New'), findsNWidgets(5));
    expect(find.text("Couldn't mark as unread"), findsOneWidget);
    await tap(tester, 'RETRY');
    expect(find.text('New'), findsNWidgets(6));
  });

  testWidgets('options sheet switches Dark mode and Bangla smoothly in place', (tester) async {
    final container = await pumpApp(tester);
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();

    await tap(tester, 'Dark');
    expect(container.read(themeModeControllerProvider), ThemeMode.dark);

    await tap(tester, 'বাংলা');
    expect(find.text('সেটিংস ও ডিবাগ'), findsOneWidget);
    expect(find.text('বিজ্ঞপ্তি'), findsOneWidget);

    // Dismiss the sheet and verify Bangla digits in notice time.
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(find.textContaining('৯:৪৫ পূর্বাহ্ণ'), findsOneWidget);
  });

  testWidgets('loading state shows chip and card skeletons before smoothly revealing notices', (tester) async {
    await pumpApp(
      tester,
      splashDuration: const Duration(milliseconds: 20),
      loadDelay: const Duration(milliseconds: 300),
      settleAfterPump: false,
    );

    // Advance past splash + transition while the 300ms mock load is still running.
    await tester.pump(const Duration(milliseconds: 50));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byType(NoticeSkeletonList), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 250));
    await tester.pumpAndSettle();
    expect(find.byType(NoticeSkeletonList), findsNothing);
    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets('Unread filter smoothly animates card removal on swipe and re-insertion on Undo', (tester) async {
    await pumpApp(tester);
    await tap(tester, 'Unread');
    expect(find.text('Class rescheduled'), findsOneWidget);

    await tester.drag(find.text('Class rescheduled'), const Offset(300, 0));
    await tester.pumpAndSettle();
    expect(find.text('Class rescheduled'), findsNothing);

    await tap(tester, 'UNDO');
    expect(find.text('Class rescheduled'), findsOneWidget);
  });
}
