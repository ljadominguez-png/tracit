import '../models/lfu_variant.dart';
import '../models/page_frame.dart';
import '../models/simulation_step.dart';

class LfuEngine {
  static const int minFrames = 2;
  static const int maxFrames = 8;

  static List<SimulationStep> simulate({
    required List<String> sequence,
    required int frameCount,
    required LfuVariant variant,
    int agingInterval = 4,
  }) {
    final safeFrameCount = frameCount.clamp(minFrames, maxFrames);
    final safeAgingInterval = agingInterval.clamp(2, 10);

    var frames = List<PageFrame>.generate(
      safeFrameCount,
      (i) => PageFrame(frameIndex: i),
    );

    final steps = <SimulationStep>[];
    var hits = 0;
    var faults = 0;
    var evictions = 0;

    for (var stepIdx = 0; stepIdx < sequence.length; stepIdx++) {
      final requested = sequence[stepIdx];
      var agingTriggered = false;

      // Reset transient per-step markers
      var working = frames
          .map(
            (f) => f.copyWith(
              wasAgedThisStep: false,
              isHitThisStep: false,
              isInsertedThisStep: false,
              wasEvictedThisStep: false,
              clearEvicted: true,
              isNextVictimCandidate: false,
            ),
          )
          .toList();

      // Periodic Aging Decay (right-shift frequency by 1 every N steps)
      if (variant == LfuVariant.lfuAging &&
          stepIdx > 0 &&
          stepIdx % safeAgingInterval == 0) {
        agingTriggered = true;
        working = working.map((f) {
          if (f.isEmpty) return f;
          final decayed = (f.frequency >> 1).clamp(1, 1 << 30);
          return f.copyWith(
            frequency: decayed,
            wasAgedThisStep: decayed != f.frequency,
          );
        }).toList();
      }

      final agingPrefixPlain = agingTriggered
          ? 'Aging cycle ran (frequencies halved to prevent stale lock-in). '
          : '';
      final agingPrefixTech = agingTriggered
          ? '[AGING_DECAY @ t=$stepIdx: freq >>= 1] '
          : '';

      // 1. Check for Page Hit
      final hitIndex = working.indexWhere((f) => f.processName == requested);
      if (hitIndex != -1) {
        hits++;
        final existing = working[hitIndex];
        final newFreq = existing.frequency + 1;

        working[hitIndex] = existing.copyWith(
          frequency: newFreq,
          lastUsedStep: stepIdx,
          isHitThisStep: true,
        );

        working = _markNextVictim(working, variant);

        steps.add(
          SimulationStep(
            stepIndex: stepIdx,
            requestedProcess: requested,
            isHit: true,
            frames: working,
            targetFrameIndex: hitIndex,
            evictedProcess: null,
            agingTriggered: agingTriggered,
            tieBreakerTriggered: false,
            plainExplanation:
                '${agingPrefixPlain}Page Hit! "$requested" is already loaded in Frame[$hitIndex]. '
                'Its usage count increases from ${existing.frequency} to $newFreq, keeping it safer from eviction.',
            technicalExplanation:
                '${agingPrefixTech}HIT on "$requested" in Frame[$hitIndex]: '
                'freq ${existing.frequency} -> $newFreq, lastUsedStep=$stepIdx, loadedAtStep=${existing.loadedAtStep}.',
            decisionReason:
                'Retained in Frame[$hitIndex] (HIT): frequency incremented to $newFreq.',
            cumulativeHits: hits,
            cumulativeFaults: faults,
            cumulativeEvictions: evictions,
            variant: variant,
          ),
        );
        frames = working;
        continue;
      }

      // 2. Page Fault -> Check Free Frame
      faults++;
      final freeIndex = working.indexWhere((f) => f.isEmpty);
      if (freeIndex != -1) {
        working[freeIndex] = PageFrame(
          frameIndex: freeIndex,
          processName: requested,
          frequency: 1,
          loadedAtStep: stepIdx,
          lastUsedStep: stepIdx,
          isInsertedThisStep: true,
        );

        working = _markNextVictim(working, variant);

        steps.add(
          SimulationStep(
            stepIndex: stepIdx,
            requestedProcess: requested,
            isHit: false,
            frames: working,
            targetFrameIndex: freeIndex,
            evictedProcess: null,
            agingTriggered: agingTriggered,
            tieBreakerTriggered: false,
            plainExplanation:
                '${agingPrefixPlain}Page Fault! "$requested" was not in memory, so the OS placed it into empty Frame[$freeIndex] with a starting count of 1.',
            technicalExplanation:
                '${agingPrefixTech}COLD_MISS on "$requested": allocated free Frame[$freeIndex], '
                'initialized freq=1, loadedAtStep=$stepIdx, lastUsedStep=$stepIdx.',
            decisionReason:
                'Allocated empty Frame[$freeIndex] (FAULT): no eviction required.',
            cumulativeHits: hits,
            cumulativeFaults: faults,
            cumulativeEvictions: evictions,
            variant: variant,
          ),
        );
        frames = working;
        continue;
      }

      // 3. Page Fault + Full Memory -> Select Victim
      final victimSelection = _selectVictim(working, variant);
      final victimIndex = victimSelection.victimIndex;
      final victim = working[victimIndex];
      final evictedName = victim.processName!;
      evictions++;

      working[victimIndex] = PageFrame(
        frameIndex: victimIndex,
        processName: requested,
        frequency: 1,
        loadedAtStep: stepIdx,
        lastUsedStep: stepIdx,
        isInsertedThisStep: true,
        wasEvictedThisStep: true,
        evictedProcessName: evictedName,
      );

      working = _markNextVictim(working, variant);

      final tiePlain = victimSelection.tieOccurred
          ? (variant == LfuVariant.lfuLru
              ? ' Multiple frames tied at frequency ${victim.frequency}, so LRU tie-breaker picked "$evictedName" because it was used least recently (step ${victim.lastUsedStep + 1}).'
              : ' Multiple frames tied at frequency ${victim.frequency}, so FIFO tie-breaker picked "$evictedName" because it entered memory earliest (step ${victim.loadedAtStep + 1}).')
          : ' "$evictedName" had the lowest frequency (${victim.frequency}) among all frames.';

      final tieTech = victimSelection.tieOccurred
          ? (variant == LfuVariant.lfuLru
              ? 'TIE_BREAK(LRU): ${victimSelection.tiedCount} frames at min_freq=${victim.frequency}; selected min(lastUsedStep)=${victim.lastUsedStep}.'
              : 'TIE_BREAK(FIFO): ${victimSelection.tiedCount} frames at min_freq=${victim.frequency}; selected min(loadedAtStep)=${victim.loadedAtStep}.')
          : 'UNIQUE_MIN: freq=${victim.frequency} strictly lowest.';

      steps.add(
        SimulationStep(
          stepIndex: stepIdx,
          requestedProcess: requested,
          isHit: false,
          frames: working,
          targetFrameIndex: victimIndex,
          evictedProcess: evictedName,
          agingTriggered: agingTriggered,
          tieBreakerTriggered: victimSelection.tieOccurred,
          plainExplanation:
              '${agingPrefixPlain}Page Fault & Eviction! Memory is full, so "$evictedName" was evicted from Frame[$victimIndex] and replaced by "$requested".$tiePlain',
          technicalExplanation:
              '${agingPrefixTech}EVICT "$evictedName" @ Frame[$victimIndex] -> LOAD "$requested" (freq=1). $tieTech',
          decisionReason:
              'Evicted "$evictedName" from Frame[$victimIndex] (freq=${victim.frequency}, '
              'loaded@${victim.loadedAtStep + 1}, used@${victim.lastUsedStep + 1}). $tieTech',
          cumulativeHits: hits,
          cumulativeFaults: faults,
          cumulativeEvictions: evictions,
          variant: variant,
        ),
      );
      frames = working;
    }

    return steps;
  }

  static List<PageFrame> _markNextVictim(
    List<PageFrame> frames,
    LfuVariant variant,
  ) {
    if (frames.any((f) => f.isEmpty)) return frames;
    final preview = _selectVictim(frames, variant).victimIndex;
    return frames
        .asMap()
        .entries
        .map(
          (e) => e.value.copyWith(isNextVictimCandidate: e.key == preview),
        )
        .toList();
  }

  static _VictimResult _selectVictim(
    List<PageFrame> frames,
    LfuVariant variant,
  ) {
    var bestIdx = 0;
    for (var i = 1; i < frames.length; i++) {
      if (_isBetterVictim(frames[i], frames[bestIdx], variant)) {
        bestIdx = i;
      }
    }
    final minFreq = frames[bestIdx].frequency;
    final tiedCount = frames.where((f) => f.frequency == minFreq).length;
    return _VictimResult(
      victimIndex: bestIdx,
      tieOccurred: tiedCount > 1,
      tiedCount: tiedCount,
    );
  }

  static bool _isBetterVictim(
    PageFrame candidate,
    PageFrame currentBest,
    LfuVariant variant,
  ) {
    if (candidate.frequency != currentBest.frequency) {
      return candidate.frequency < currentBest.frequency;
    }
    if (variant == LfuVariant.lfuLru) {
      if (candidate.lastUsedStep != currentBest.lastUsedStep) {
        return candidate.lastUsedStep < currentBest.lastUsedStep;
      }
      return candidate.loadedAtStep < currentBest.loadedAtStep;
    }
    // Standard LFU & LFU+Aging break ties via FIFO arrival order
    return candidate.loadedAtStep < currentBest.loadedAtStep;
  }
}

class _VictimResult {
  const _VictimResult({
    required this.victimIndex,
    required this.tieOccurred,
    required this.tiedCount,
  });

  final int victimIndex;
  final bool tieOccurred;
  final int tiedCount;
}