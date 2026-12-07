import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/smoking_area.dart';
import 'korean_english_converter.dart';

enum AppLanguage { ko, en }

/// 앱 전역 언어 상태 관리 (초기값은 기기 시스템 언어 자동 감지)
class LanguageController extends ValueNotifier<AppLanguage> {
  static final LanguageController instance = LanguageController._internal();

  LanguageController._internal() : super(_detectInitialLanguage());

  static AppLanguage _detectInitialLanguage() {
    final code = PlatformDispatcher.instance.locale.languageCode.toLowerCase();
    return code == 'ko' ? AppLanguage.ko : AppLanguage.en;
  }

  bool get isEnglish => value == AppLanguage.en;

  void toggle() {
    value = isEnglish ? AppLanguage.ko : AppLanguage.en;
  }

  void setLanguage(AppLanguage language) {
    value = language;
  }
}

/// 위젯 트리 하위(바텀시트 포함)에 현재 언어를 전파하는 InheritedNotifier
class AppLanguageScope extends InheritedNotifier<LanguageController> {
  const AppLanguageScope({
    super.key,
    required LanguageController controller,
    required super.child,
  }) : super(notifier: controller);

  static AppLanguage of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppLanguageScope>();
    return scope?.notifier?.value ?? LanguageController.instance.value;
  }
}

/// 앱 전체 한국어 / 영어 정적 문자열 카탈로그
class AppStrings {
  final AppLanguage language;

  const AppStrings(this.language);

  factory AppStrings.of(BuildContext context) {
    return AppStrings(AppLanguageScope.of(context));
  }

  bool get isEnglish => language == AppLanguage.en;

  // 앱 공통
  String get appTitle => isEnglish ? 'Smoke Finder' : '담뱃불좀꺼줄래';

  // 스플래시 화면
  String get splashSubtitle =>
      isEnglish ? 'Smoking & No-Smoking Map' : '내 주변 흡연·금연구역 지도';
  String get healthWarningTitle =>
      isEnglish ? 'Health Warning!' : '잠깐! 건강 경고!';
  String get healthWarningSubtitle =>
      isEnglish ? 'Quit Smoking & Secondhand Smoke' : '금연 및 간접흡연 주의';
  String get healthWarningBody1 => isEnglish
      ? 'Smoking is a major cause of fatal diseases\nsuch as lung cancer, stroke, and heart disease.'
      : '흡연은 폐암, 뇌졸중, 심혈관 질환 등\n각종 치명적인 질병의 주요 원인이 됩니다.';
  String get healthWarningBody2 => isEnglish
      ? 'To protect non-smokers from secondhand smoke,\nplease smoke only in designated smoking areas.'
      : '비흡연자의 간접흡연 피해를 예방하기 위해\n반드시 지정된 흡연구역에서만 흡연해 주세요.';
  String get quitlineText =>
      isEnglish ? 'Quitline (Korea): 1544-9030' : '금연상담전화 : 국번없이 1544-9030';
  String get findingLocation =>
      isEnglish ? 'Finding your location...' : '현재 위치를 찾는 중...';

  // 지도 화면
  String get drawingMap => isEnglish ? 'Drawing the map...' : '지도를 그리는 중...';
  String get filterAll => isEnglish ? 'All' : '전체보기';
  String get filterSmoking => isEnglish ? 'Smoking' : '흡연구역';
  String get filterNonSmoking => isEnglish ? 'No-Smoking' : '금연구역';
  String get hintProvinceSticker => isEnglish
      ? 'Tap a province sticker to zoom into districts!'
      : '시·도 스티커를 누르면 시·군·구로 확대돼요!';
  String get hintDistrictSticker => isEnglish
      ? 'Tap a district sticker to see zones!'
      : '시·군·구 스티커를 누르면 구역이 보여요!';
  String get tooltipNorth => isEnglish ? 'Align North' : '북쪽 맞추기';
  String get tooltipLanguage => isEnglish ? '한국어로 전환' : 'Switch to English';
  String get languageButtonLabel => isEnglish ? '한' : 'EN';
  String get tooltipZoomIn => isEnglish ? 'Zoom in' : '확대';
  String get tooltipZoomOut => isEnglish ? 'Zoom out' : '축소';
  String get tooltipMyLocation => isEnglish ? 'My location' : '내 위치로 이동';

  // 상단 상태 배너
  String get insideSmokingTitle =>
      isEnglish ? 'Inside a Smoking Area!' : '여긴 흡연구역 내부예요!';
  String get defaultSmokingName =>
      isEnglish ? 'Designated Smoking Area' : '지정 흡연구역';
  String get insideNonSmokingTitle =>
      isEnglish ? 'Wait! No-Smoking Zone!' : '잠깐! 지정 금연구역이에요!';
  String get defaultNonSmokingName =>
      isEnglish ? 'Designated No-Smoking Area' : '지정 금연구역';
  String insideNonSmokingSubtitle(String areaName) =>
      isEnglish ? '$areaName (Fine applies)' : '$areaName (과태료 주의)';
  String get generalAreaTitle =>
      isEnglish ? 'General Area' : '현재 일반 구역이에요';
  String nearestSmokingSubtitle(String distance, String areaName) => isEnglish
      ? 'Nearest smoking area: $distance ($areaName)'
      : '내 주변 가까운 흡연구역: $distance ($areaName)';
  String get noNearbySmoking => isEnglish
      ? 'No registered smoking areas nearby'
      : '내 주변에 등록된 흡연구역이 없어요';

  // 구역 상세 바텀시트
  String get noRoadAddress =>
      isEnglish ? 'No road address available' : '도로명주소 정보 없음';
  String get noLotAddress =>
      isEnglish ? 'No lot address available' : '지번주소 정보 없음';
  String get badgeNonSmoking => isEnglish ? 'No-Smoking' : '금연구역';
  String get badgeSmoking => isEnglish ? 'Smoking' : '흡연구역';
  String get nonSmokingWarning => isEnglish
      ? 'This is a designated no-smoking zone! Smoking here may result in a fine of up to 100,000 KRW.'
      : '여기는 지정 금연구역이에요! 흡연 시 과태료(최대 10만원)가 부과될 수 있어요.';
  String get badgeRoad => isEnglish ? 'Road' : '도로명';
  String get badgeLot => isEnglish ? 'Lot' : '지번';
  String get copyLabelRoad => isEnglish ? 'Road address' : '도로명주소';
  String get copyLabelLot => isEnglish ? 'Lot address' : '지번주소';
  String copyTooltip(String label) => isEnglish ? 'Copy $label' : '$label 복사';
  String copiedMessage(String label) => isEnglish
      ? '$label copied to clipboard!'
      : '$label(이)가 클립보드에 복사됐어요!';
  String distanceAway(String distance) =>
      isEnglish ? '$distance away' : '$distance 거리';
  String effectiveRadius(int meters) =>
      isEnglish ? '• Radius ${meters}m' : '• 유효 반경 ${meters}m';
  String refDate(String date) =>
      isEnglish ? '· Updated $date' : '· 기준일 $date';
  String get publicDataSource => isEnglish
      ? 'Source: Public Data Portal Korea No-Smoking Zone Standard Data (KOGL Type 1)'
      : '출처: 공공데이터포털 전국금연구역표준데이터 (공공누리 제1유형: 출처표시)';
  String get confirmButton => isEnglish ? 'Got it!' : '확인했어요!';

  /// 구역명 표시 (영어 모드에서는 로컬 키워드·로마자 변환 적용)
  String displayAreaName(SmokingArea area) {
    final trimmed = area.name.trim();
    if (!isEnglish) return area.name;
    if (trimmed.isEmpty || trimmed == '지정 금연구역') {
      return defaultNonSmokingName;
    }
    if (trimmed == '지정 흡연구역') {
      return defaultSmokingName;
    }
    return KoreanEnglishConverter.toEnglishAreaName(trimmed);
  }

  /// 영어 모드에서 영문 구역명 아래 병기할 한글 원문 (변환 결과가 원문과 다를 때만)
  String? originalKoreanAreaName(SmokingArea area) {
    if (!isEnglish) return null;
    final trimmed = area.name.trim();
    if (trimmed.isEmpty ||
        trimmed == '지정 금연구역' ||
        trimmed == '지정 흡연구역' ||
        !KoreanEnglishConverter.hasHangul(trimmed)) {
      return null;
    }
    return trimmed;
  }

  /// 도로명주소 표시 (영어 모드에서는 공식 영문주소 포맷으로 로컬 변환)
  String displayRoadAddress(SmokingArea area) {
    if (!area.hasRoadAddress) return noRoadAddress;
    if (!isEnglish) return area.roadAddress;
    return KoreanEnglishConverter.toEnglishAddress(area.roadAddress);
  }

  /// 지번주소 표시 (영어 모드에서는 영문 포맷으로 로컬 변환)
  String displayLotAddress(SmokingArea area) {
    if (!area.hasLotAddress) return noLotAddress;
    if (!isEnglish) return area.lotAddress;
    return KoreanEnglishConverter.toEnglishAddress(area.lotAddress);
  }
}
