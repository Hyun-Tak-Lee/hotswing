import 'package:flutter/material.dart';
import 'package:hotswing/src/common/constants/auth_constants.dart';
import 'package:hotswing/src/services/system/manager_auth_service.dart';
import 'package:hotswing/src/common/theme/app_colors.dart';
import 'package:hotswing/src/common/widgets/dialogs/manager_auth/manager_auth_mode.dart';
import 'package:hotswing/src/common/widgets/dialogs/manager_auth/manager_auth_submit_button.dart';
import 'package:hotswing/src/common/widgets/dialogs/manager_auth/manager_password_field.dart';

/// 특정 화면(예: 선수 관리)에 진입하기 위한 관리자 인증 오버레이 다이얼로그 (공통 위젯).
class ManagerAuthOverlay extends StatefulWidget {
  /// [ManagerAuthOverlay] 생성자.
  const ManagerAuthOverlay({super.key});

  @override
  State<ManagerAuthOverlay> createState() => _ManagerAuthOverlayState();
}

class _ManagerAuthOverlayState extends State<ManagerAuthOverlay> {
  final ManagerAuthService _authService = ManagerAuthService();
  final TextEditingController _passwordController = TextEditingController();

  ManagerAuthMode _currentMode = ManagerAuthMode.verifyManager;
  bool _isLoading = true;
  bool _isVerifying = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _checkInitialState();
  }

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final baseColors = context.baseColors;
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: isLandscape ? 12 : 24,
      ),
      child: Container(
        width: isLandscape ? 440 : 400,
        padding: isLandscape
            ? const EdgeInsets.symmetric(horizontal: 24, vertical: 14)
            : const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: baseColors.cardBg,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: baseColors.cardBorderColor),
          boxShadow: [
            BoxShadow(
              color: baseColors.cardShadow,
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // X (닫기) 버튼
              Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  icon: Icon(Icons.close, color: baseColors.textSecondary),
                  onPressed: () => Navigator.of(context).pop(false),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ),

              // 가로 모드에서는 세로 공간 확보를 위해 대형 아이콘 숨김
              if (!isLandscape) ...[
                Icon(
                  Icons.admin_panel_settings,
                  size: 64,
                  color: baseColors.primaryAccent,
                ),
                const SizedBox(height: 20),
              ],

              Text(
                _currentMode.title,
                style: TextStyle(
                  fontSize: isLandscape ? 19 : 24,
                  fontWeight: FontWeight.bold,
                  color: baseColors.textPrimary,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                _currentMode.subtitle,
                style: TextStyle(
                  fontSize: isLandscape ? 13 : 14,
                  color: baseColors.textSecondary,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: isLandscape ? 14 : 32),
              ManagerPasswordField(
                controller: _passwordController,
                hintText: _currentMode.hintText,
                errorText: _errorMessage,
                isVerifying: _isVerifying,
                onSubmitted: _handleSubmit,
              ),
              SizedBox(height: isLandscape ? 14 : 24),
              ManagerAuthSubmitButton(
                isVerifying: _isVerifying,
                onPressed: _handleSubmit,
              ),

              // 비밀번호 재설정 버튼 (인증 모드일 때만 표시)
              if (_currentMode == ManagerAuthMode.verifyManager) ...[
                SizedBox(height: isLandscape ? 8 : 16),
                TextButton(
                  onPressed: () {
                    setState(() {
                      _currentMode = ManagerAuthMode.verifyActivationForReset;
                      _passwordController.clear();
                      _errorMessage = null;
                    });
                  },
                  child: Text(
                    '비밀번호를 잊으셨나요? (재설정)',
                    style: TextStyle(color: baseColors.textSecondary),
                  ),
                ),
              ],

              // 마스터 비밀번호 확인 중이거나 새 비밀번호 설정 중일 때 '우회 진입' 옵션 제공
              if (_currentMode != ManagerAuthMode.verifyManager) ...[
                SizedBox(height: isLandscape ? 8 : 16),
                TextButton(
                  onPressed: _isVerifying ? null : _enterWithActivationPassword,
                  child: Text(
                    _currentMode == ManagerAuthMode.setNewManagerPassword
                        ? '비밀번호 변경 없이 진입하기'
                        : '마스터 비밀번호로 즉시 진입',
                    style: TextStyle(color: baseColors.primaryAccent),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================
  // Private Helper Methods
  // ==========================================

  Future<void> _checkInitialState() async {
    final hasPassword = await _authService.hasManagerPassword();
    if (!mounted) return;
    setState(() {
      _currentMode = hasPassword
          ? ManagerAuthMode.verifyManager
          : ManagerAuthMode.verifyActivationForInit;
      _isLoading = false;
    });
  }

  /// 활성화(마스터) 비밀번호로 관리자 비밀번호 변경 없이 즉시 진입합니다.
  Future<void> _enterWithActivationPassword() async {
    if (_currentMode == ManagerAuthMode.setNewManagerPassword) {
      // 이미 마스터 비밀번호 검증이 완료된 상태
      Navigator.of(context).pop(true);
    } else {
      // 현재 마스터 비밀번호 입력창인 경우, 여기서 바로 검증 후 진입 시도
      final password = _passwordController.text;
      if (password.isEmpty) {
        setState(() => _errorMessage = '활성화 비밀번호를 입력하세요.');
        return;
      }
      setState(() {
        _isVerifying = true;
        _errorMessage = null;
      });
      final isValid = await _authService.verifyActivationPassword(password);
      if (!mounted) return;
      setState(() => _isVerifying = false);
      if (isValid) {
        Navigator.of(context).pop(true);
      } else {
        setState(() => _errorMessage = '활성화 비밀번호가 일치하지 않습니다.');
      }
    }
  }

  Future<void> _handleSubmit() async {
    if (_isVerifying || _passwordController.text.isEmpty) return;

    setState(() {
      _isVerifying = true;
      _errorMessage = null;
    });

    try {
      await _submitPassword(_passwordController.text);
    } finally {
      if (mounted) setState(() => _isVerifying = false);
    }
  }

  Future<void> _submitPassword(String password) async {
    switch (_currentMode) {
      case ManagerAuthMode.verifyManager:
        final isValid = await _authService.verifyManagerPassword(password);
        if (!mounted) return;
        if (isValid) {
          Navigator.of(context).pop(true);
        } else {
          setState(() {
            _errorMessage = '비밀번호가 일치하지 않습니다.';
            _passwordController.clear();
          });
        }
        break;

      case ManagerAuthMode.verifyActivationForInit:
      case ManagerAuthMode.verifyActivationForReset:
        final isValid = await _authService.verifyActivationPassword(password);
        if (!mounted) return;
        if (isValid) {
          setState(() {
            _currentMode = ManagerAuthMode.setNewManagerPassword;
            _passwordController.clear();
          });
        } else {
          setState(() {
            _errorMessage = '활성화 비밀번호가 일치하지 않습니다.';
            _passwordController.clear();
          });
        }
        break;

      case ManagerAuthMode.setNewManagerPassword:
        if (password.length < AuthConstants.minManagerPasswordLength) {
          setState(() {
            _errorMessage =
                '비밀번호는 ${AuthConstants.minManagerPasswordLength}자리 이상이어야 합니다.';
          });
          return;
        }
        await _authService.setManagerPassword(password);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('관리자 비밀번호가 설정되었습니다.')));
          Navigator.of(context).pop(true); // 새 비밀번호 설정 완료 시 인증 통과로 처리
        }
        break;
    }
  }
}
