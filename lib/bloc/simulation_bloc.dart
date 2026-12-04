import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracit/algorithms/app_page_generators.dart';
import '../algorithms/lfu_engine.dart';
import '../models/history_log_entry.dart';
import '../models/lfu_variant.dart';
import '../models/simulation_step.dart';
import '../theme/neo_brutalist_theme.dart';
import 'simulation_event.dart';
import 'simulation_state.dart';

class SimulationBloc extends Bloc<SimulationEvent, SimulationState> {
  SimulationBloc() : super(_initialState()) {
    on<SectionChanged>(_onSectionChanged);
    on<ThemeModeChanged>(_onThemeModeChanged);
    on<VariantChanged>(_onVariantChanged);
    on<FrameCountChanged>(_onFrameCountChanged);
    on<AgingIntervalChanged>(_onAgingIntervalChanged);
    on<PresetApplied>(_onPresetApplied);
    on<RandomSequenceGenerated>(_onRandomSequenceGenerated);
    on<CustomSequenceSubmitted>(_onCustomSequenceSubmitted);
    on<ExplanationModeToggled>(_onExplanationModeToggled);
    on<StepForwardRequested>(_onStepForward);
    on<StepBackwardRequested>(_onStepBackward);
    on<JumpToStepRequested>(_onJumpToStep);
    on<PlayPauseToggled>(_onPlayPauseToggled);
    on<PlaybackSpeedChanged>(_onPlaybackSpeedChanged);
    on<SimulationResetRequested>(_onReset);
    on<HistoryLogCleared>(_onHistoryLogCleared);
  }

  Timer? _ticker;

  static SimulationState _initialState() {
    final defaultPreset = AppPageGenerator.presets.first;
    final steps = LfuEngine.simulate(
      sequence: defaultPreset.sequence,
      frameCount: defaultPreset.recommendedFrames,
      variant: LfuVariant.standardFifo,
      agingInterval: 4,
    );
    return SimulationState(
      activeSection: AppSection.simulate,
      themeMode: AppThemeMode.defaultLime,
      variant: LfuVariant.standardFifo,
      frameCount: defaultPreset.recommendedFrames,
      agingInterval: 4,
      sequence: defaultPreset.sequence,
      steps: steps,
      currentStepIndex: 0,
      isPlaying: false,
      stepsPerSecond: 1.5,
      isTechnicalExplanation: false,
      historyLog: [
        _createLogEntry(steps.first),
      ],
      activePresetName: defaultPreset.name,
    );
  }

  static HistoryLogEntry _createLogEntry(SimulationStep step) {
    final now = DateTime.now();
    return HistoryLogEntry(
      id: '${now.microsecondsSinceEpoch}-${step.stepIndex}',
      timestamp: now,
      stepNumber: step.stepIndex + 1,
      variant: step.variant,
      requestedProcess: step.requestedProcess,
      isHit: step.isHit,
      frameIndex: step.targetFrameIndex,
      evictedProcess: step.evictedProcess,
      detail: step.decisionReason,
    );
  }

  void _startTimer(double stepsPerSecond) {
    _stopTimer();
    final ms = (1000 / stepsPerSecond).round().clamp(220, 2500);
    _ticker = Timer.periodic(Duration(milliseconds: ms), (_) {
      if (state.canStepForward) {
        add(const StepForwardRequested());
      } else {
        add(const PlayPauseToggled());
      }
    });
  }

  void _stopTimer() {
    _ticker?.cancel();
    _ticker = null;
  }



  SimulationState _recompute({
    required SimulationState base,
    LfuVariant? variant,
    int? frameCount,
    int? agingInterval,
    List<String>? sequence,
    String? presetName,
  }) {
    _stopTimer();
    final nextVariant = variant ?? base.variant;
    final nextFrames = (frameCount ?? base.frameCount)
        .clamp(LfuEngine.minFrames, LfuEngine.maxFrames);
    final nextAging = (agingInterval ?? base.agingInterval).clamp(2, 10);
    final nextSeq = sequence ?? base.sequence;

    final newSteps = LfuEngine.simulate(
      sequence: nextSeq,
      frameCount: nextFrames,
      variant: nextVariant,
      agingInterval: nextAging,
    );

    final startIdx = newSteps.isEmpty ? -1 : 0;
    final updatedLog = List<HistoryLogEntry>.from(base.historyLog);
    if (startIdx == 0) {
      updatedLog.insert(0, _createLogEntry(newSteps.first));
    }

    return base.copyWith(
      variant: nextVariant,
      frameCount: nextFrames,
      agingInterval: nextAging,
      sequence: nextSeq,
      steps: newSteps,
      currentStepIndex: startIdx,
      isPlaying: false,
      historyLog: updatedLog.take(120).toList(),
      activePresetName: presetName ?? base.activePresetName,
    );
  }

  void _onSectionChanged(SectionChanged event, Emitter<SimulationState> emit) {
    emit(state.copyWith(activeSection: event.section));
  }

  void _onThemeModeChanged(
    ThemeModeChanged event,
    Emitter<SimulationState> emit,
  ) {
    emit(state.copyWith(themeMode: event.themeMode));
  }

  void _onVariantChanged(VariantChanged event, Emitter<SimulationState> emit) {
    emit(_recompute(base: state, variant: event.variant));
  }

  void _onFrameCountChanged(
      FrameCountChanged event, Emitter<SimulationState> emit) {
    emit(_recompute(base: state, frameCount: event.frameCount));
  }

  void _onAgingIntervalChanged(
      AgingIntervalChanged event, Emitter<SimulationState> emit) {
    emit(_recompute(base: state, agingInterval: event.interval));
  }

  void _onPresetApplied(PresetApplied event, Emitter<SimulationState> emit) {
    emit(
      _recompute(
        base: state,
        sequence: event.preset.sequence,
        frameCount: event.preset.recommendedFrames,
        presetName: event.preset.name,
      ),
    );
  }

  void _onRandomSequenceGenerated(
      RandomSequenceGenerated event, Emitter<SimulationState> emit) {
    final randomSeq =
        AppPageGenerator.generateRandomSequence(length: event.length);
    emit(
      _recompute(
        base: state,
        sequence: randomSeq,
        presetName: 'Randomized Workload',
      ),
    );
  }

  void _onCustomSequenceSubmitted(
      CustomSequenceSubmitted event, Emitter<SimulationState> emit) {
    if (event.sequence.isEmpty) return;
    emit(
      _recompute(
        base: state,
        sequence: event.sequence,
        presetName: 'Custom Sequence',
      ),
    );
  }

  void _onExplanationModeToggled(
      ExplanationModeToggled event, Emitter<SimulationState> emit) {
    emit(state.copyWith(isTechnicalExplanation: event.isTechnical));
  }

  void _onStepForward(
      StepForwardRequested event, Emitter<SimulationState> emit) {
    if (!state.canStepForward) {
      _stopTimer();
      emit(state.copyWith(isPlaying: false));
      return;
    }
    final nextIdx = state.currentStepIndex + 1;
    final step = state.steps[nextIdx];
    final updatedLog = [_createLogEntry(step), ...state.historyLog]
        .take(120)
        .toList();
    final reachedEnd = nextIdx >= state.steps.length - 1;
    if (reachedEnd) _stopTimer();

    emit(
      state.copyWith(
        currentStepIndex: nextIdx,
        historyLog: updatedLog,
        isPlaying: reachedEnd ? false : state.isPlaying,
      ),
    );
  }

  void _onStepBackward(
      StepBackwardRequested event, Emitter<SimulationState> emit) {
    _stopTimer();
    if (!state.canStepBack) return;
    emit(
      state.copyWith(
        currentStepIndex: state.currentStepIndex - 1,
        isPlaying: false,
      ),
    );
  }

  void _onJumpToStep(
      JumpToStepRequested event, Emitter<SimulationState> emit) {
    _stopTimer();
    final clamped = event.stepIndex.clamp(-1, state.steps.length - 1);
    final updatedLog = List<HistoryLogEntry>.from(state.historyLog);
    if (clamped >= 0) {
      updatedLog.insert(0, _createLogEntry(state.steps[clamped]));
    }
    emit(
      state.copyWith(
        currentStepIndex: clamped,
        isPlaying: false,
        historyLog: updatedLog.take(120).toList(),
      ),
    );
  }

  void _onPlayPauseToggled(
      PlayPauseToggled event, Emitter<SimulationState> emit) {
    if (state.isPlaying) {
      _stopTimer();
      emit(state.copyWith(isPlaying: false));
      return;
    }
    if (state.steps.isEmpty) return;

    var startIdx = state.currentStepIndex;
    if (!state.canStepForward) {
      startIdx = -1;
    }
    _startTimer(state.stepsPerSecond);
    emit(
      state.copyWith(
        currentStepIndex: startIdx,
        isPlaying: true,
      ),
    );
  }

  void _onPlaybackSpeedChanged(
      PlaybackSpeedChanged event, Emitter<SimulationState> emit) {
    final speed = event.stepsPerSecond.clamp(0.5, 4.0);
    if (state.isPlaying) {
      _startTimer(speed);
    }
    emit(state.copyWith(stepsPerSecond: speed));
  }

  void _onReset(
      SimulationResetRequested event, Emitter<SimulationState> emit) {
    _stopTimer();
    emit(
      state.copyWith(
        currentStepIndex: -1,
        isPlaying: false,
      ),
    );
  }

  void _onHistoryLogCleared(
      HistoryLogCleared event, Emitter<SimulationState> emit) {
    emit(state.copyWith(historyLog: const []));
  }

  @override
  Future<void> close() {
    _stopTimer();
    return super.close();
  }
}