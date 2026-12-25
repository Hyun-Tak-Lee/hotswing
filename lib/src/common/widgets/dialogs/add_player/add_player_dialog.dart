import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/player_constants.dart';
import 'package:hotswing/src/common/constants/skill_constants.dart';
import 'package:hotswing/src/common/forms/advanced_settings_section.dart';
import 'package:hotswing/src/common/utils/ui/responsive_utils.dart';
import 'package:hotswing/src/common/widgets/dialogs/add_player/add_player_dialog_actions.dart';
import 'package:hotswing/src/common/widgets/dialogs/add_player/add_player_dialog_title.dart';
import 'package:hotswing/src/common/widgets/dialogs/add_player/form_section_divider.dart';
import 'package:hotswing/src/common/widgets/dialogs/add_player/player_description_field.dart';
import 'package:hotswing/src/common/widgets/dialogs/add_player/player_gender_field.dart';
import 'package:hotswing/src/common/widgets/dialogs/add_player/player_group_field.dart';
import 'package:hotswing/src/common/widgets/dialogs/add_player/player_name_field.dart';
import 'package:hotswing/src/common/widgets/dialogs/add_player/player_skill_level_field.dart';
import 'package:hotswing/src/common/widgets/dialogs/add_player/player_stats_row.dart';
import 'package:hotswing/src/enums/player_feature.dart';
import 'package:hotswing/src/models/players/player.dart';
import 'package:hotswing/src/providers/players_provider.dart';
import 'package:realm/realm.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';

/// 새로운 플레이어를 추가하거나 기존 플레이어의 정보를 수정할 때 사용하는 다이얼로그 위젯입니다.
///
/// 기존 플레이어 정보([player])를 받아 수정 모드로 동작하며,
/// 추가 모드에서는 헤더의 게스트 · 운영진 토글로 역할을 선택합니다.
class AddPlayerDialog extends StatefulWidget {
  final PlayersProvider playersProvider;
  final Player? player;

  const AddPlayerDialog({
    super.key,
    required this.playersProvider,
    this.player,
  });

  @override
  State<AddPlayerDialog> createState() => _AddPlayerDialogState();
}

class _AddPlayerDialogState extends State<AddPlayerDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _rateController;

  bool _isLoaded = false;
  bool _isManager = false;
  bool _isGuest = false;

  Player? _player;
  ObjectId? _id;
  String? _name;
  String _description = '';
  int? _rate;
  PlayerGender? _selectedGender;
  String? _selectedSkillLevel;
  int? _playCount;
  int? _waitCount;
  int? _lateCount;
  List<ObjectId> _groups = [];

  final List<PlayerGender> _genders = PlayerGender.values;

  @override
  void initState() {
    super.initState();
    if (widget.player != null) {
      _id = widget.player!.id;
      _name = widget.player!.name;
      _description = widget.player!.description;
      _rate = widget.player!.rate;
      _selectedSkillLevel = widget.player!.grade;
      _selectedGender = PlayerGender.values.cast<PlayerGender?>().firstWhere(
        (element) => element?.value == widget.player!.gender,
        orElse: () => null,
      );
      _isManager = widget.player!.role == "manager";
      _isGuest = widget.player!.role == 'guest';
      _playCount = widget.player!.played;
      _waitCount = widget.player!.waited;
      _lateCount = widget.player!.lated;
      _groups = List<ObjectId>.from(widget.player!.groups);
    }
    _rateController = TextEditingController(text: _rate?.toString() ?? '');
  }

  @override
  void dispose() {
    _rateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    final playerColors = context.playerColors;
    final formColors = context.formColors;
    final bool isEditMode = widget.player != null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final mediaWidth = MediaQuery.of(context).size.width;
        final bool isTablet = ResponsiveUtils.isTablet(context);

        final double dialogWidth = isTablet ? 500.0 : mediaWidth * 0.9;

        final labelStyle = ResponsiveUtils.getResponsiveStyle(
          context,
          Theme.of(context).textTheme.bodyLarge,
        )?.copyWith(color: baseColors.textPrimary, fontWeight: FontWeight.w500);

        return AlertDialog(
          backgroundColor: baseColors.cardBg,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          titlePadding: EdgeInsets.zero,
          title: AddPlayerDialogTitle(
            isEditMode: isEditMode,
            isGuest: _isGuest,
            isManager: _isManager,
            isLoaded: _isLoaded,
            onGuestChanged: _onGuestChanged,
            onManagerChanged: _onManagerChanged,
          ),
          content: SingleChildScrollView(
            child: SizedBox(
              width: dialogWidth,
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    PlayerNameField(
                      baseColors: baseColors,
                      playerColors: playerColors,
                      formColors: formColors,
                      labelStyle: labelStyle,
                      isEditMode: isEditMode,
                      isManager: _isManager,
                      name: _name,
                      findPlayersByName: _findPlayersByName,
                      onPlayerSelected: _loadPlayerAllForms,
                      onNameSaved: (value) => _name = value,
                    ),
                    const FormSectionDivider(),
                    PlayerSkillLevelField(
                      baseColors: baseColors,
                      playerColors: playerColors,
                      formColors: formColors,
                      labelStyle: labelStyle,
                      isLoaded: _isLoaded,
                      isManager: _isManager,
                      selectedSkillLevel: _selectedSkillLevel,
                      rateController: _rateController,
                      rate: _rate,
                      maxRate: PlayerConstants.maxRate,
                      onChanged: _onSkillChanged,
                      onRateUpdated: _updateRate,
                      onRateEdited: (parsed) {
                        setState(() {
                          _rate = parsed;
                        });
                      },
                      onRateSaved: (value) => _rate = value,
                    ),
                    const FormSectionDivider(),
                    PlayerGenderField(
                      formColors: formColors,
                      isLoaded: _isLoaded,
                      selectedGender: _selectedGender,
                      genders: _genders,
                      onChanged: (newValue) {
                        setState(() {
                          _selectedGender = newValue;
                        });
                      },
                      onSaved: (value) => _selectedGender = value,
                    ),
                    const FormSectionDivider(),
                    AdvancedSettingsSection(
                      children: [
                        PlayerGroupField(
                          players: widget.playersProvider.players.values
                              .toList(),
                          currentGroups: widget.player?.groups ?? const [],
                          groups: _groups,
                          currentId: _id,
                          onSelectionChanged: (selectedOptions) {
                            setState(() {
                              _groups = selectedOptions;
                            });
                          },
                        ),
                        const FormSectionDivider(),
                        PlayerDescriptionField(
                          baseColors: baseColors,
                          playerColors: playerColors,
                          formColors: formColors,
                          labelStyle: labelStyle,
                          isManager: _isManager,
                          initialValue: _description,
                          onDescriptionSaved: (value) =>
                              _description = value?.trim() ?? '',
                        ),
                        if (isEditMode) ...[
                          const FormSectionDivider(),
                          PlayerStatsRow(
                            baseColors: baseColors,
                            playerColors: playerColors,
                            formColors: formColors,
                            labelStyle: labelStyle,
                            isManager: _isManager,
                            playCount: _playCount,
                            waitCount: _waitCount,
                            lateCount: _lateCount,
                            onPlayCountSaved: (value) => _playCount = value,
                            onWaitCountSaved: (value) => _waitCount = value,
                            onLateCountSaved: (value) => _lateCount = value,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          actions: <Widget>[
            const AddPlayerCancelButton(),
            AddPlayerSubmitButton(
              isEditMode: isEditMode,
              isManager: _isManager,
              onPressed: _submit,
            ),
          ],
        );
      },
    );
  }

  // ==========================================
  // Private Helper Methods
  // ==========================================

  /// 이름 입력 시 자동완성을 위해 플레이어를 검색합니다.
  ///
  /// [textEditingValue]의 텍스트를 접두사로 사용하여 일치하는 플레이어 목록을 반환합니다.
  Iterable<Player> _findPlayersByName(TextEditingValue textEditingValue) {
    if (_isLoaded) {
      setState(() {
        _isLoaded = false;
      });
    }
    if (textEditingValue.text.isEmpty) {
      return const Iterable<Player>.empty();
    }
    return widget.playersProvider.findPlayersByPrefix(
      textEditingValue.text,
      10,
    );
  }

  /// 자동완성에서 선택된 플레이어의 정보를 폼의 각 필드에 로드합니다.
  void _loadPlayerAllForms(Player player) {
    setState(() {
      _isLoaded = true;
      _player = player;
      _name = player.name;
      _description = player.description;
      _rate = player.rate;
      _rateController.text = player.rate.toString();
      _selectedSkillLevel = player.grade;
      _selectedGender = PlayerGender.values.cast<PlayerGender?>().firstWhere(
        (element) => element?.value == player.gender,
        orElse: () => null,
      );
      _isManager = player.role == "manager";
      _isGuest = player.role == 'guest';
      _groups = List<ObjectId>.from(player.groups);
    });
  }

  /// 입력된 폼 데이터를 검증하고, 유효한 경우 이전 화면으로 데이터를 반환하며 다이얼로그를 닫습니다.
  void _submit() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      String role = "user";
      if (_isGuest) {
        role = 'guest';
      } else if (_isManager) {
        role = "manager";
      }

      Navigator.of(context).pop({
        'name': _name,
        'rate': _rate,
        'grade': _selectedSkillLevel,
        'gender': _selectedGender?.value,
        'role': role,
        'played': _playCount ?? 0,
        'waited': _waitCount ?? 0,
        'lated': _lateCount ?? 0,
        'groups': _groups,
        'description': _description,
        'loaded': _isLoaded,
        'player': _player,
      });
    }
  }

  void _onGuestChanged(bool value) {
    setState(() {
      _isGuest = value;
      if (value) _isManager = false;
    });
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _onManagerChanged(bool value) {
    setState(() {
      _isManager = value;
    });
    FocusManager.instance.primaryFocus?.unfocus();
    _updateRate(_rate ?? 0); // Re-clamping on role switch
  }

  void _onSkillChanged(String? newValue) {
    setState(() {
      _selectedSkillLevel = newValue;
      if (newValue != null &&
          SkillConstants.levelToRate.containsKey(newValue)) {
        _updateRate(SkillConstants.levelToRate[newValue]!);
      }
    });
  }

  /// 레이팅을 주어진 [newRate]로 업데이트합니다.
  /// 값은 0에서 [PlayerConstants.maxRate] 사이로 제한됩니다.
  void _updateRate(int newRate) {
    final clampedRate = newRate.clamp(0, PlayerConstants.maxRate);
    setState(() {
      _rate = clampedRate;
      _rateController.text = clampedRate.toString();
    });
  }
}
