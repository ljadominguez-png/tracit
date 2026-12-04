import 'package:equatable/equatable.dart';
import 'lfu_variant.dart';
import 'page_frame.dart';

class SimulationStep extends Equatable {
  const SimulationStep({
    required this.stepIndex,
    required this.requestedProcess,
    required this.isHit,
    required this.frames,
    required this.targetFrameIndex,
    required this.evictedProcess,
    required this.agingTriggered,
    required this.tieBreakerTriggered,
    required this.plainExplanation,
    required this.technicalExplanation,
    required this.decisionReason,
    required this.cumulativeHits,
    required this.cumulativeFaults,
    required this.cumulativeEvictions,
    required this.variant,
  });

  final int stepIndex;
  final String requestedProcess;
  final bool isHit;
  final List<PageFrame> frames;
  final int targetFrameIndex;
  final String? evictedProcess;
  final bool agingTriggered;
  final bool tieBreakerTriggered;
  final String plainExplanation;
  final String technicalExplanation;
  final String decisionReason;
  final int cumulativeHits;
  final int cumulativeFaults;
  final int cumulativeEvictions;
  final LfuVariant variant;

  double get hitRatio =>
      (stepIndex + 1) == 0 ? 0 : (cumulativeHits / (stepIndex + 1)) * 100.0;

  double get faultRatio =>
      (stepIndex + 1) == 0 ? 0 : (cumulativeFaults / (stepIndex + 1)) * 100.0;

  @override
  List<Object?> get props => [
        stepIndex,
        requestedProcess,
        isHit,
        frames,
        targetFrameIndex,
        evictedProcess,
        agingTriggered,
        tieBreakerTriggered,
        plainExplanation,
        technicalExplanation,
        decisionReason,
        cumulativeHits,
        cumulativeFaults,
        cumulativeEvictions,
        variant,
      ];
}