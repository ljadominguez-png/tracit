import 'package:equatable/equatable.dart';
import '../models/history_log_entry.dart';
import '../models/lfu_variant.dart';
import '../models/page_frame.dart';
import '../models/simulation_step.dart';
import '../theme/neo_brutalist_theme.dart';
import 'simulation_event.dart';

class SimulationState extends Equatable {
  const SimulationState({
    required this.activeSection,
    required this.themeMode,
    required this.variant,
    required this.frameCount,
    required this.agingInterval,
    required this.sequence,
    required this.steps,
    required this.currentStepIndex,
    required this.isPlaying,
    required this.stepsPerSecond,
    required this.isTechnicalExplanation,
    required this.historyLog,
    required this.activePresetName,
  });

  final AppSection activeSection;
  final AppThemeMode themeMode;
  final LfuVariant variant;
  final int frameCount;
  final int agingInterval;
  final List<String> sequence;
  final List<SimulationStep> steps;
  final int currentStepIndex;
  final bool isPlaying;
  final double stepsPerSecond;
  final bool isTechnicalExplanation;
  final List<HistoryLogEntry> historyLog;
  final String activePresetName;

  bool get canStepBack => currentStepIndex >= 0;
  bool get canStepForward => currentStepIndex < steps.length - 1;

  SimulationStep? get currentStep =>
      (currentStepIndex >= 0 && currentStepIndex < steps.length)
          ? steps[currentStepIndex]
          : null;

  List<PageFrame> get displayedFrames {
    final step = currentStep;
    if (step != null) return step.frames;
    return List<PageFrame>.generate(
      frameCount,
      (i) => PageFrame(frameIndex: i),
    );
  }

  int get totalReferencesEvaluated => currentStepIndex + 1;
  int get totalHits => currentStep?.cumulativeHits ?? 0;
  int get totalFaults => currentStep?.cumulativeFaults ?? 0;
  int get totalEvictions => currentStep?.cumulativeEvictions ?? 0;

  double get hitRatePercent => totalReferencesEvaluated == 0
      ? 0.0
      : (totalHits / totalReferencesEvaluated) * 100.0;

  double get faultRatePercent => totalReferencesEvaluated == 0
      ? 0.0
      : (totalFaults / totalReferencesEvaluated) * 100.0;

  int get tieBreakerCount => steps
      .take(totalReferencesEvaluated)
      .where((s) => s.tieBreakerTriggered)
      .length;

  int get agingCycleCount => steps
      .take(totalReferencesEvaluated)
      .where((s) => s.agingTriggered)
      .length;

  SimulationState copyWith({
    AppSection? activeSection,
    AppThemeMode? themeMode,
    LfuVariant? variant,
    int? frameCount,
    int? agingInterval,
    List<String>? sequence,
    List<SimulationStep>? steps,
    int? currentStepIndex,
    bool? isPlaying,
    double? stepsPerSecond,
    bool? isTechnicalExplanation,
    List<HistoryLogEntry>? historyLog,
    String? activePresetName,
  }) {
    return SimulationState(
      activeSection: activeSection ?? this.activeSection,
      themeMode: themeMode ?? this.themeMode,
      variant: variant ?? this.variant,
      frameCount: frameCount ?? this.frameCount,
      agingInterval: agingInterval ?? this.agingInterval,
      sequence: sequence ?? this.sequence,
      steps: steps ?? this.steps,
      currentStepIndex: currentStepIndex ?? this.currentStepIndex,
      isPlaying: isPlaying ?? this.isPlaying,
      stepsPerSecond: stepsPerSecond ?? this.stepsPerSecond,
      isTechnicalExplanation:
          isTechnicalExplanation ?? this.isTechnicalExplanation,
      historyLog: historyLog ?? this.historyLog,
      activePresetName: activePresetName ?? this.activePresetName,
    );
  }

  @override
  List<Object?> get props => [
        activeSection,
        themeMode,
        variant,
        frameCount,
        agingInterval,
        sequence,
        steps,
        currentStepIndex,
        isPlaying,
        stepsPerSecond,
        isTechnicalExplanation,
        historyLog,
        activePresetName,
      ];
}