import 'package:equatable/equatable.dart';

class PageFrame extends Equatable {
  const PageFrame({
    required this.frameIndex,
    this.processName,
    this.frequency = 0,
    this.loadedAtStep = -1,
    this.lastUsedStep = -1,
    this.wasAgedThisStep = false,
    this.isHitThisStep = false,
    this.isInsertedThisStep = false,
    this.wasEvictedThisStep = false,
    this.evictedProcessName,
    this.isNextVictimCandidate = false,
  });

  final int frameIndex;
  final String? processName;
  final int frequency;
  final int loadedAtStep;
  final int lastUsedStep;
  final bool wasAgedThisStep;
  final bool isHitThisStep;
  final bool isInsertedThisStep;
  final bool wasEvictedThisStep;
  final String? evictedProcessName;
  final bool isNextVictimCandidate;

  bool get isEmpty => processName == null;

  PageFrame copyWith({
    int? frameIndex,
    String? processName,
    bool clearProcess = false,
    int? frequency,
    int? loadedAtStep,
    int? lastUsedStep,
    bool? wasAgedThisStep,
    bool? isHitThisStep,
    bool? isInsertedThisStep,
    bool? wasEvictedThisStep,
    String? evictedProcessName,
    bool clearEvicted = false,
    bool? isNextVictimCandidate,
  }) {
    return PageFrame(
      frameIndex: frameIndex ?? this.frameIndex,
      processName: clearProcess ? null : (processName ?? this.processName),
      frequency: frequency ?? this.frequency,
      loadedAtStep: loadedAtStep ?? this.loadedAtStep,
      lastUsedStep: lastUsedStep ?? this.lastUsedStep,
      wasAgedThisStep: wasAgedThisStep ?? this.wasAgedThisStep,
      isHitThisStep: isHitThisStep ?? this.isHitThisStep,
      isInsertedThisStep: isInsertedThisStep ?? this.isInsertedThisStep,
      wasEvictedThisStep: wasEvictedThisStep ?? this.wasEvictedThisStep,
      evictedProcessName: clearEvicted
          ? null
          : (evictedProcessName ?? this.evictedProcessName),
      isNextVictimCandidate:
          isNextVictimCandidate ?? this.isNextVictimCandidate,
    );
  }

  @override
  List<Object?> get props => [
        frameIndex,
        processName,
        frequency,
        loadedAtStep,
        lastUsedStep,
        wasAgedThisStep,
        isHitThisStep,
        isInsertedThisStep,
        wasEvictedThisStep,
        evictedProcessName,
        isNextVictimCandidate,
      ];
}