import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_naver_map/flutter_naver_map.dart';
import 'l10n/app_strings.dart';
import 'screens/splash_screen.dart';
import 'theme/sketch_theme.dart';

const String _kNaverMapClientId = 'u4khak4251';

/// 모바일(Android/iOS)에서 네이버 지도 SDK 초기화 성공 여부
bool isNaverMapInitialized = false;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final isMobile = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  if (isMobile) {
    try {
      await FlutterNaverMap().init(
        clientId: _kNaverMapClientId,
        onAuthFailed: (ex) {
          debugPrint('Naver Map auth failed: $ex');
        },
      );
      isNaverMapInitialized = true;
    } catch (e) {
      debugPrint('Naver Map init error: $e');
    }
  }

  runApp(const SmokeFinderApp());
}

class SmokeFinderApp extends StatelessWidget {
  const SmokeFinderApp({super.key});

  @override
  Widget build(BuildContext context) {
    final languageController = LanguageController.instance;

    return AppLanguageScope(
      controller: languageController,
      child: ValueListenableBuilder<AppLanguage>(
        valueListenable: languageController,
        builder: (context, language, _) {
          final s = AppStrings(language);
          return MaterialApp(
            title: s.appTitle,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: SketchColors.smokeAmber,
                primary: SketchColors.ink,
                surface: SketchColors.paper,
              ),
              scaffoldBackgroundColor: SketchColors.paper,
              useMaterial3: true,
              fontFamily: SketchTextStyles.fontFamily,
              snackBarTheme: SnackBarThemeData(
                backgroundColor: SketchColors.ink,
                contentTextStyle: SketchTextStyles.body(
                  size: 16,
                  color: SketchColors.paper,
                  weight: FontWeight.w700,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: const BorderSide(color: SketchColors.smokeYellow, width: 2),
                ),
              ),
            ),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
