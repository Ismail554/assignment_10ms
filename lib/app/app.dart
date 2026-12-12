import 'package:assignment/core/app_providers.dart';
import 'package:assignment/core/theme/app_motion.dart';
import 'package:assignment/core/theme/app_theme.dart';
import 'package:assignment/features/notices/presentation/notices_view.dart';
import 'package:assignment/features/splash/presentation/splash_view.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class MyApp extends ConsumerStatefulWidget {
  const MyApp({super.key, this.splashDuration = const Duration(milliseconds: 1850)});

  final Duration splashDuration;

  @override
  ConsumerState<MyApp> createState() => _MyAppState();
}

class _MyAppState extends ConsumerState<MyApp> {
  (String, Size)? _themeCacheKey;
  ThemeData? _lightTheme;
  ThemeData? _darkTheme;

  late final GoRouter _router = GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        pageBuilder: (context, state) => _buildTransitionPage(
          key: state.pageKey,
          child: SplashView(duration: widget.splashDuration),
        ),
      ),
      GoRoute(
        path: '/notices',
        pageBuilder: (context, state) => _buildTransitionPage(key: state.pageKey, child: const NoticesView()),
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  CustomTransitionPage<void> _buildTransitionPage({required LocalKey key, required Widget child}) {
    return CustomTransitionPage<void>(
      key: key,
      transitionDuration: const Duration(milliseconds: 520),
      reverseTransitionDuration: const Duration(milliseconds: 420),
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        if (context.reduceMotion) return child;

        final inCurve = CurveTween(curve: AppMotion.emphasized);
        final outCurve = CurveTween(curve: AppMotion.exit);

        return FadeTransition(
          opacity: secondaryAnimation.drive(Tween(begin: 1.0, end: 0.0).chain(outCurve)),
          child: ScaleTransition(
            scale: secondaryAnimation.drive(Tween(begin: 1.0, end: 1.04).chain(outCurve)),
            child: FadeTransition(
              opacity: animation.drive(inCurve),
              child: SlideTransition(
                position: animation.drive(Tween(begin: const Offset(0, 0.04), end: Offset.zero).chain(inCurve)),
                child: ScaleTransition(
                  scale: animation.drive(Tween(begin: 0.97, end: 1.0).chain(inCurve)),
                  child: child,
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeControllerProvider);
    final locale = context.locale;

    return ScreenUtilPlusInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        final cacheKey = (locale.languageCode, MediaQuery.sizeOf(context));
        if (_themeCacheKey != cacheKey) {
          _themeCacheKey = cacheKey;
          _lightTheme = AppTheme.light(locale);
          _darkTheme = AppTheme.dark(locale);
        }

        return MaterialApp.router(
          onGenerateTitle: (_) => 'app_title'.tr(),
          debugShowCheckedModeBanner: false,
          routerConfig: _router,
          theme: _lightTheme,
          darkTheme: _darkTheme,
          themeMode: themeMode,
          themeAnimationDuration: context.motion(AppMotion.slow),
          themeAnimationCurve: AppMotion.emphasized,
          localizationsDelegates: [...context.localizationDelegates, ...GlobalMaterialLocalizations.delegates],
          supportedLocales: context.supportedLocales,
          locale: locale,
        );
      },
    );
  }
}
