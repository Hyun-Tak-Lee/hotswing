import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/option_constants.dart';
import 'package:provider/provider.dart';
import 'package:hotswing/src/providers/options_provider.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:hotswing/src/providers/theme_provider.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_int_slider_card.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_section_header.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_slider_card.dart';
import 'package:hotswing/src/screens/settings/widgets/setting_switch_tile.dart';

/// 테마 모드, 코트 수, 매칭 알고리즘 가중치 및 비활동 멤버 정리 등 환경설정을 관리하는 화면 위젯.
class SettingsScreen extends StatefulWidget {
  /// [SettingsScreen] 생성자.
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isThemeExpanded = true;
  bool _isCourtExpanded = true;
  bool _isMatchingExpanded = true;
  bool _isPlayerExpanded = true;

  @override
  Widget build(BuildContext context) {
    final themeProvider = context.watch<ThemeProvider>();
    final optionsProvider = context.watch<OptionsProvider>();
    // 좌측 메뉴 등에서 코트 배치가 바뀌면 코트 수 하한 안내도 함께 갱신되도록 선별 구독
    final lastOccupiedCourtNumber = context.select<PlayersProvider, int>(
      (p) => p.lastOccupiedAssignedCourtNumber,
    );

    final baseColors = context.baseColors;
    final colorScheme = context.colorScheme;

    final dynamicCardBg = baseColors.cardBg;
    final dynamicCardShadow = baseColors.cardShadow;
    final dynamicBorder = Border.all(color: baseColors.cardBorderColor);
    final dynamicText = baseColors.textPrimary;
    final dynamicPrimary = baseColors.primaryAccent;
    final dynamicDarkAccent = baseColors.darkAccent;
    final dynamicInactiveTrack = baseColors.inactiveTrack;
    final dynamicThumb = baseColors.thumbColor;

    final isTablet = ResponsiveUtils.isTablet(context);
    final textScale = ResponsiveUtils.getTextScale(context);
    final iconAndFontSize = (isTablet ? 24.0 : 18.0) * textScale;
    final headerFontSize = iconAndFontSize * 1.2;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView.builder(
        padding: EdgeInsets.symmetric(
          horizontal: isTablet ? 32.0 : 16.0,
          vertical: 24.0,
        ),
        itemCount: 4,
        itemBuilder: (context, index) {
          switch (index) {
            case 0:
              // 테마 설정 섹션
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingSectionHeader(
                    title: '테마 설정',
                    fontSize: headerFontSize,
                    isExpanded: _isThemeExpanded,
                    onToggle: () =>
                        setState(() => _isThemeExpanded = !_isThemeExpanded),
                    colorScheme: colorScheme,
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox(width: double.infinity),
                    secondChild: Container(
                      margin: const EdgeInsets.only(bottom: 24.0, top: 4.0),
                      decoration: BoxDecoration(
                        color: dynamicCardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: dynamicBorder,
                        boxShadow: [
                          BoxShadow(
                            color: dynamicCardShadow,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20.0,
                          vertical: 16.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '화면 모드 설정',
                              style: TextStyle(
                                fontSize: iconAndFontSize,
                                fontWeight: FontWeight.bold,
                                color: dynamicText,
                              ),
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: SegmentedButton<ThemeMode>(
                                segments: const <ButtonSegment<ThemeMode>>[
                                  ButtonSegment<ThemeMode>(
                                    value: ThemeMode.system,
                                    label: Text('시스템 설정'),
                                    icon: Icon(Icons.brightness_auto),
                                  ),
                                  ButtonSegment<ThemeMode>(
                                    value: ThemeMode.light,
                                    label: Text('라이트 모드'),
                                    icon: Icon(Icons.light_mode),
                                  ),
                                  ButtonSegment<ThemeMode>(
                                    value: ThemeMode.dark,
                                    label: Text('다크 모드'),
                                    icon: Icon(Icons.dark_mode),
                                  ),
                                ],
                                selected: <ThemeMode>{themeProvider.themeMode},
                                onSelectionChanged:
                                    (Set<ThemeMode> newSelection) {
                                      context.read<ThemeProvider>().setThemeMode(
                                        newSelection.first,
                                      );
                                    },
                                showSelectedIcon: false,
                              ),
                            ),
                            const SizedBox(height: 16),
                            const Divider(height: 32.0),
                            SettingSwitchTile(
                              title: '화면 항상 켜기',
                              subtitle: '경기 운영 중 화면이 꺼지지 않도록 유지합니다',
                              value: optionsProvider.keepScreenOn,
                              onChanged: (bool value) {
                                context.read<OptionsProvider>().setKeepScreenOn(value);
                              },
                              iconAndFontSize: iconAndFontSize,
                            ),
                          ],
                        ),
                      ),
                    ),
                    crossFadeState: _isThemeExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 300),
                  ),
                  const SizedBox(height: 16),
                ],
              );

            case 1:
              // 코트 관리 섹션
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingSectionHeader(
                    title: '코트 관리',
                    fontSize: headerFontSize,
                    isExpanded: _isCourtExpanded,
                    onToggle: () =>
                        setState(() => _isCourtExpanded = !_isCourtExpanded),
                    colorScheme: colorScheme,
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox(width: double.infinity),
                    secondChild: Container(
                      margin: const EdgeInsets.only(bottom: 24.0, top: 4.0),
                      decoration: BoxDecoration(
                        color: dynamicCardBg,
                        borderRadius: BorderRadius.circular(16),
                        border: dynamicBorder,
                        boxShadow: [
                          BoxShadow(
                            color: dynamicCardShadow,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                            spreadRadius: 1,
                          ),
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20.0,
                          vertical: 16.0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '코트 수 설정',
                                    style: TextStyle(
                                      fontSize: iconAndFontSize,
                                      fontWeight: FontWeight.bold,
                                      color: dynamicText,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: dynamicPrimary.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${optionsProvider.numberOfSections}개',
                                    style: TextStyle(
                                      fontSize: iconAndFontSize,
                                      fontWeight: FontWeight.bold,
                                      color: dynamicDarkAccent,
                                    ),
                                  ),
                                ),
                                const Expanded(child: SizedBox()),
                              ],
                            ),
                            const SizedBox(height: 16),
                            SliderTheme(
                              data: SliderTheme.of(context).copyWith(
                                activeTrackColor: dynamicPrimary,
                                inactiveTrackColor: dynamicInactiveTrack,
                                thumbColor: dynamicThumb,
                                overlayColor: dynamicPrimary.withValues(
                                  alpha: 0.2,
                                ),
                                valueIndicatorColor: dynamicPrimary,
                                trackHeight: 6.0,
                              ),
                              child: Slider(
                                value: optionsProvider.numberOfSections
                                    .toDouble(),
                                min: OptionConstants.minNumberOfSections
                                    .toDouble(),
                                max: OptionConstants.maxNumberOfSections
                                    .toDouble(),
                                divisions:
                                    OptionConstants.maxNumberOfSections -
                                    OptionConstants.minNumberOfSections,
                                label: optionsProvider.numberOfSections
                                    .round()
                                    .toString(),
                                onChanged: (double value) {
                                  final options = context
                                      .read<OptionsProvider>();
                                  final players = context
                                      .read<PlayersProvider>();
                                  // 선수가 배정된 코트가 사라지지 않도록, 선수가 있는 마지막 코트까지만 줄일 수 있습니다.
                                  final int newNumberOfSections = math.max(
                                    value.round(),
                                    players.lastOccupiedAssignedCourtNumber,
                                  );
                                  if (newNumberOfSections ==
                                      options.numberOfSections) {
                                    return;
                                  }
                                  options.setNumberOfSections(
                                    newNumberOfSections,
                                  );
                                  players.updateAssignedPlayersListCount(
                                    newNumberOfSections,
                                  );
                                },
                              ),
                            ),
                            if (lastOccupiedCourtNumber >
                                OptionConstants.minNumberOfSections)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  '$lastOccupiedCourtNumber번 코트에 선수가 있어 '
                                  '$lastOccupiedCourtNumber개 미만으로 줄일 수 없습니다',
                                  style: TextStyle(
                                    fontSize: iconAndFontSize * 0.7,
                                    color: baseColors.textSecondary,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    crossFadeState: _isCourtExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 300),
                  ),
                  const SizedBox(height: 16),
                ],
              );

            case 2:
              // 매칭 조건 설정 섹션
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingSectionHeader(
                    title: '매칭 조건 설정',
                    fontSize: headerFontSize,
                    isExpanded: _isMatchingExpanded,
                    onToggle: () => setState(
                      () => _isMatchingExpanded = !_isMatchingExpanded,
                    ),
                    colorScheme: colorScheme,
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox(width: double.infinity),
                    secondChild: Padding(
                      padding: const EdgeInsets.only(top: 4.0),
                      child: Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.symmetric(vertical: 8.0),
                            decoration: BoxDecoration(
                              color: dynamicCardBg,
                              borderRadius: BorderRadius.circular(16),
                              border: dynamicBorder,
                              boxShadow: [
                                BoxShadow(
                                  color: dynamicCardShadow,
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                                vertical: 16.0,
                              ),
                              child: SettingSwitchTile(
                                title: '운영진 대기 (교류전 제외)',
                                value: optionsProvider.reserveManager,
                                onChanged: (bool value) {
                                  context.read<OptionsProvider>().setReserveManager(value);
                                },
                                iconAndFontSize: iconAndFontSize,
                              ),
                            ),
                          ),
                          SettingSliderCard(
                            title: '실력 매칭',
                            leftText: '2명씩 균등',
                            rightText: '4인 균등',
                            value: optionsProvider.skillWeight,
                            onChanged: (double value) => context
                                .read<OptionsProvider>()
                                .setSkillWeight(value),
                            iconAndFontSize: iconAndFontSize,
                          ),
                          SettingSliderCard(
                            title: '성별 분포',
                            leftText: '남2여2 혼성',
                            rightText: '단일 성별 위주',
                            value: optionsProvider.genderWeight,
                            onChanged: (double value) => context
                                .read<OptionsProvider>()
                                .setGenderWeight(value),
                            iconAndFontSize: iconAndFontSize,
                          ),
                          SettingSliderCard(
                            title: '대기 횟수 우선순위',
                            leftText: '조합 우선',
                            rightText: '대기 긴 사람 우선',
                            value: optionsProvider.waitedWeight,
                            onChanged: (double value) => context
                                .read<OptionsProvider>()
                                .setWaitedWeight(value),
                            iconAndFontSize: iconAndFontSize,
                          ),
                          SettingSliderCard(
                            title: '경기 횟수 보정',
                            leftText: '무시',
                            rightText: '균등한 경기 수 반영',
                            value: optionsProvider.playedWeight,
                            onChanged: (double value) => context
                                .read<OptionsProvider>()
                                .setPlayedWeight(value),
                            iconAndFontSize: iconAndFontSize,
                          ),
                          SettingSliderCard(
                            title: '중복 매칭 피하기',
                            leftText: '무시',
                            rightText: '다양한 사람과 매칭',
                            value: optionsProvider.playedWithWeight,
                            onChanged: (double value) => context
                                .read<OptionsProvider>()
                                .setPlayedWithWeight(value),
                            iconAndFontSize: iconAndFontSize,
                          ),
                          SettingIntSliderCard(
                            title: '무작위 수치',
                            leftText: '최적 조합',
                            rightText: '랜덤성 부여',
                            value: optionsProvider.randomPoolSize,
                            min: OptionConstants.minRandomPoolSize,
                            max: OptionConstants.maxRandomPoolSize,
                            divisions:
                                OptionConstants.maxRandomPoolSize -
                                OptionConstants.minRandomPoolSize,
                            unit: '',
                            onChanged: (int value) => context
                                .read<OptionsProvider>()
                                .setRandomPoolSize(value),
                            iconAndFontSize: iconAndFontSize,
                          ),
                        ],
                      ),
                    ),
                    crossFadeState: _isMatchingExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 300),
                  ),
                  const SizedBox(height: 16),
                ],
              );

            case 3:
              // 멤버 관리 섹션
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingSectionHeader(
                    title: '멤버 관리',
                    fontSize: headerFontSize,
                    isExpanded: _isPlayerExpanded,
                    onToggle: () =>
                        setState(() => _isPlayerExpanded = !_isPlayerExpanded),
                    colorScheme: colorScheme,
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox(width: double.infinity),
                    secondChild: Padding(
                      padding: const EdgeInsets.only(top: 4.0, bottom: 24.0),
                      child: SettingIntSliderCard(
                        title: '미활동 멤버 정리 기간',
                        leftText: '${OptionConstants.minInactiveDays}일',
                        rightText: '${OptionConstants.maxInactiveDays}일',
                        value: optionsProvider.inactiveDaysThreshold,
                        min: OptionConstants.minInactiveDays,
                        max: OptionConstants.maxInactiveDays,
                        divisions:
                            (OptionConstants.maxInactiveDays -
                                OptionConstants.minInactiveDays) ~/
                            OptionConstants.inactiveDaysStep,
                        unit: '일',
                        onChanged: (int value) => context
                            .read<OptionsProvider>()
                            .setInactiveDaysThreshold(value),
                        iconAndFontSize: iconAndFontSize,
                      ),
                    ),
                    crossFadeState: _isPlayerExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 300),
                  ),
                  const SizedBox(height: 32),
                ],
              );

            default:
              return const SizedBox.shrink();
          }
        },
      ),
    );
  }
}
