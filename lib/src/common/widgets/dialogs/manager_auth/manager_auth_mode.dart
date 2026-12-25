import 'package:hotswing/src/common/constants/auth_constants.dart';

/// 관리자 인증 다이얼로그의 진행 단계와 단계별 안내 문구.
enum ManagerAuthMode {
  verifyManager(
    title: '관리자 인증',
    subtitle: '해당 기능에 접근하려면 관리자 비밀번호를 입력하세요.',
    hintText: '관리자 비밀번호 입력',
  ),
  verifyActivationForInit(
    title: '관리자 비밀번호 초기 설정',
    subtitle: '초기 설정을 위해 앱 활성화 비밀번호를 입력하세요.',
    hintText: '활성화 비밀번호 입력',
  ),
  verifyActivationForReset(
    title: '관리자 비밀번호 재설정',
    subtitle: '재설정을 위해 앱 활성화 비밀번호를 입력하세요.',
    hintText: '활성화 비밀번호 입력',
  ),
  setNewManagerPassword(
    title: '새 관리자 비밀번호 설정',
    subtitle: '사용할 관리자 비밀번호를 입력하세요.',
    hintText: '새 관리자 비밀번호 (${AuthConstants.minManagerPasswordLength}자리 이상)',
  );

  final String title;
  final String subtitle;
  final String hintText;

  const ManagerAuthMode({
    required this.title,
    required this.subtitle,
    required this.hintText,
  });
}
