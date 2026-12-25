import 'dart:math';
import 'package:hotswing/src/models/options/option.dart';

/// 매칭 후보 및 점수를 보관하는 경량 클래스.
class MatchCandidate<T> {
  final T item;
  double score;

  MatchCandidate(this.item, this.score);
}

/// 점수 상위 후보군에서 무작위로 후보를 선택하는 선택기.
class MatchCandidateSelector {
  final Options _options;
  final Random _random;

  /// 후보 풀 크기([Options.randomPoolSize])와 난수 생성기를 받아 생성합니다.
  const MatchCandidateSelector(this._options, this._random);

  /// 점수 상위 [Options.randomPoolSize]개 후보 중 하나를 무작위로 반환합니다.
  T? selectTop<T>(List<MatchCandidate<T>> candidates) {
    if (candidates.isEmpty) return null;

    // 공통 정렬 로직 사용 (무작위성 확보 및 점수 정렬)
    _shuffleAndSort(candidates);

    final poolSize = min(_options.randomPoolSize, candidates.length);
    return candidates[_random.nextInt(poolSize)].item;
  }

  /// 리스트를 무작위로 섞은 후 점수 내림차순으로 정렬하는 공통 로직
  void _shuffleAndSort<T>(List<MatchCandidate<T>> candidates) {
    if (candidates.isEmpty) return;

    // 정렬 전 무작위로 섞어서 점수가 같을 때의 무작위성 확보
    candidates.shuffle(_random);
    candidates.sort((a, b) => b.score.compareTo(a.score));
  }
}
