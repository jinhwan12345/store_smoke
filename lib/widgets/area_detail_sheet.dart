import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/app_strings.dart';
import '../models/smoking_area.dart';
import '../theme/sketch_theme.dart';
import 'sketch_widgets.dart';

class AreaDetailSheet extends StatelessWidget {
  final SmokingArea area;
  final double? distanceInMeters;

  const AreaDetailSheet({
    super.key,
    required this.area,
    this.distanceInMeters,
  });

  String _formatDistance(double meters) {
    if (meters >= 1000) {
      return '${(meters / 1000).toStringAsFixed(1)}km';
    }
    return '${meters.toInt()}m';
  }

  void _copyToClipboard(BuildContext context, AppStrings s, String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(s.copiedMessage(label)),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final isNonSmoking = area.isNonSmoking;
    final roadAddr = s.displayRoadAddress(area);
    final lotAddr = s.displayLotAddress(area);
    final koreanOriginalName = s.originalKoreanAreaName(area);
    // 영어 모드에서는 도로명주소가 있을 때 불필요한 지번 카드를 생략해 가독성 유지
    final showRoadCard = area.hasRoadAddress || !area.hasLotAddress;
    final showLotCard = area.hasLotAddress && (!s.isEnglish || !area.hasRoadAddress);

    final themeColor = isNonSmoking ? SketchColors.noSmokeRed : SketchColors.smokeAmber;
    final badgeFill = isNonSmoking ? SketchColors.noSmokeFill : SketchColors.smokeFill;
    final iconAsset = isNonSmoking
        ? 'assets/images/doodle_no_smoke.png'
        : 'assets/images/doodle_smoke.png';
    final fallbackIcon = isNonSmoking ? Icons.smoke_free : Icons.smoking_rooms;

    return Align(
      alignment: Alignment.bottomCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 0),
          decoration: const BoxDecoration(
            color: SketchColors.paper,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            border: Border(
              top: BorderSide(color: SketchColors.ink, width: 2.8),
              left: BorderSide(color: SketchColors.ink, width: 2.8),
              right: BorderSide(color: SketchColors.ink, width: 2.8),
            ),
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
            child: NotebookPaperBackground(
              showMarginLine: false,
              showDoodles: false,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 대충 그린 드래그 핸들
                        Center(
                          child: Container(
                            width: 48,
                            height: 5,
                            decoration: BoxDecoration(
                              color: SketchColors.ink.withOpacity(0.28),
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // 제목 및 구역 타입 스티커
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            SketchCircle(
                              size: 46,
                              fillColor: SketchColors.paper,
                              borderColor: themeColor,
                              strokeWidth: 2.2,
                              shadowOffset: const Offset(2, 2.5),
                              seed: area.id.hashCode,
                              child: Padding(
                                padding: const EdgeInsets.all(5),
                                child: Image.asset(
                                  iconAsset,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) => Icon(
                                    fallbackIcon,
                                    color: themeColor,
                                    size: 22,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    s.displayAreaName(area),
                                    style: SketchTextStyles.title(
                                      size: 22,
                                      color: SketchColors.ink,
                                    ),
                                  ),
                                  if (koreanOriginalName != null) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      koreanOriginalName,
                                      style: SketchTextStyles.body(
                                        size: 13.5,
                                        color: SketchColors.inkMuted,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Transform.rotate(
                              angle: 0.03,
                              child: SketchBox(
                                fillColor: badgeFill,
                                borderColor: themeColor,
                                shadowColor: SketchColors.ink,
                                shadowOffset: const Offset(2, 2.5),
                                strokeWidth: 1.8,
                                cornerRadius: 14,
                                doubleStroke: false,
                                seed: 61,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                child: Text(
                                  isNonSmoking ? s.badgeNonSmoking : s.badgeSmoking,
                                  style: SketchTextStyles.label(
                                    size: 14.5,
                                    color: isNonSmoking
                                        ? SketchColors.noSmokeDark
                                        : const Color(0xFF92400E),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // 금연구역 경고 메모 박스
                        if (isNonSmoking)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: SketchBox(
                              fillColor: SketchColors.noSmokeFill,
                              borderColor: SketchColors.noSmokeRed,
                              shadowColor: SketchColors.noSmokeRed,
                              shadowOffset: const Offset(2.5, 3),
                              showHatchShadow: true,
                              strokeWidth: 2.0,
                              cornerRadius: 14,
                              seed: 71,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  const SketchIcon(
                                    glyph: SketchGlyph.warning,
                                    size: 24,
                                    color: SketchColors.noSmokeRed,
                                    strokeWidth: 2.2,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      s.nonSmokingWarning,
                                      style: SketchTextStyles.body(
                                        size: 15,
                                        color: SketchColors.noSmokeDark,
                                        weight: FontWeight.w700,
                                        height: 1.3,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        // 1. 도로명 주소 메모 카드
                        if (showRoadCard)
                          _buildAddressCard(
                            context: context,
                            s: s,
                            badgeLabel: s.badgeRoad,
                            badgeColor: SketchColors.blueFill,
                            badgeBorderColor: SketchColors.bluePen,
                            address: roadAddr,
                            subtitle: s.isEnglish && area.hasRoadAddress
                                ? area.roadAddress
                                : null,
                            canCopy: area.hasRoadAddress,
                            copyLabel: s.copyLabelRoad,
                            seed: 81,
                          ),

                        if (showRoadCard && showLotCard)
                          const SizedBox(height: 8),

                        // 2. 지번 주소 메모 카드
                        if (showLotCard)
                          _buildAddressCard(
                            context: context,
                            s: s,
                            badgeLabel: s.badgeLot,
                            badgeColor: SketchColors.safeFill,
                            badgeBorderColor: SketchColors.tealPen,
                            address: lotAddr,
                            subtitle: s.isEnglish && area.hasLotAddress
                                ? area.lotAddress
                                : null,
                            canCopy: true,
                            copyLabel: s.copyLabelLot,
                            seed: 82,
                          ),

                        const SizedBox(height: 12),
                        const SketchDivider(seed: 93),
                        const SizedBox(height: 8),

                        // 거리 & 반경 & 면적 & 기준일자 (Wrap으로 오버플로우 방지)
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            if (distanceInMeters != null)
                              HighlighterText(
                                text: s.distanceAway(_formatDistance(distanceInMeters!)),
                                highlightColor: SketchColors.smokeYellow,
                                style: SketchTextStyles.label(
                                  size: 17,
                                  color: SketchColors.ink,
                                ),
                              ),
                            Text(
                              s.effectiveRadius(area.radius.toInt()),
                              style: SketchTextStyles.body(
                                size: 15.5,
                                color: SketchColors.ink,
                                weight: FontWeight.w700,
                              ),
                            ),
                            if (area.areaAr > 0)
                              Text(
                                '(${area.areaAr.toInt()}㎡)',
                                style: SketchTextStyles.body(
                                  size: 14.5,
                                  color: SketchColors.inkMuted,
                                ),
                              ),
                            if (area.refDate.isNotEmpty)
                              Text(
                                s.refDate(area.refDate),
                                style: SketchTextStyles.body(
                                  size: 14,
                                  color: SketchColors.inkLight,
                                ),
                              ),
                          ],
                        ),

                        // 공공데이터 출처
                        if (isNonSmoking) ...[
                          const SizedBox(height: 12),
                          SketchBox(
                            fillColor: SketchColors.paperWarm,
                            borderColor: SketchColors.inkLight,
                            shadowOffset: Offset.zero,
                            strokeWidth: 1.3,
                            cornerRadius: 10,
                            doubleStroke: false,
                            seed: 99,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                            child: Row(
                              children: [
                                Image.asset(
                                  'assets/images/kogl_type1.png',
                                  height: 20,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const SizedBox(),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    s.publicDataSource,
                                    style: SketchTextStyles.body(
                                      size: 12.5,
                                      color: SketchColors.inkMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        const SizedBox(height: 16),

                        // 확인 손그림 버튼
                        SizedBox(
                          width: double.infinity,
                          child: SketchButton(
                            fillColor: SketchColors.smokeYellow,
                            borderColor: SketchColors.ink,
                            seed: 55,
                            onPressed: () => Navigator.pop(context),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const SketchIcon(
                                  glyph: SketchGlyph.check,
                                  size: 20,
                                  color: SketchColors.ink,
                                  strokeWidth: 2.6,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  s.confirmButton,
                                  style: SketchTextStyles.title(
                                    size: 20,
                                    color: SketchColors.ink,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAddressCard({
    required BuildContext context,
    required AppStrings s,
    required String badgeLabel,
    required Color badgeColor,
    required Color badgeBorderColor,
    required String address,
    String? subtitle,
    required bool canCopy,
    required String copyLabel,
    required int seed,
  }) {
    return SketchBox(
      fillColor: SketchColors.paper,
      borderColor: SketchColors.ink,
      shadowOffset: const Offset(2, 2.5),
      strokeWidth: 1.7,
      cornerRadius: 12,
      doubleStroke: false,
      seed: seed,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SketchBox(
            fillColor: badgeColor,
            borderColor: badgeBorderColor,
            shadowOffset: Offset.zero,
            strokeWidth: 1.5,
            cornerRadius: 8,
            doubleStroke: false,
            seed: seed + 5,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            child: Text(
              badgeLabel,
              style: SketchTextStyles.label(
                size: 13.5,
                color: badgeBorderColor,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  address,
                  style: SketchTextStyles.body(
                    size: 15.5,
                    color: canCopy ? SketchColors.ink : SketchColors.inkLight,
                    weight: FontWeight.w700,
                  ),
                ),
                if (subtitle != null && subtitle.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: SketchTextStyles.body(
                      size: 12.5,
                      color: SketchColors.inkMuted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (canCopy)
            Tooltip(
              message: s.copyTooltip(copyLabel),
              child: GestureDetector(
                onTap: () => _copyToClipboard(context, s, address, copyLabel),
                child: MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: Padding(
                    padding: const EdgeInsets.all(6),
                    child: const SketchIcon(
                      glyph: SketchGlyph.copy,
                      size: 18,
                      color: SketchColors.inkMuted,
                      strokeWidth: 2.0,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
