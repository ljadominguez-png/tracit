import 'package:equatable/equatable.dart';
import 'package:tracit/algorithms/app_page_generators.dart';
import 'package:tracit/theme/neo_brutalist_theme.dart';
import '../models/lfu_variant.dart';

enum AppSection { simulate, analysis, about }

abstract class SimulationEvent extends Equatable {
  const SimulationEvent();

  @override
  List<Object?> get props => [];
}

class SectionChanged extends SimulationEvent {
  const SectionChanged(this.section);
  final AppSection section;

  @override
  List<Object?> get props => [section];
}

class VariantChanged extends SimulationEvent {
  const VariantChanged(this.variant);
  final LfuVariant variant;

  @override
  List<Object?> get props => [variant];
}

class FrameCountChanged extends SimulationEvent {
  const FrameCountChanged(this.frameCount);
  final int frameCount;

  @override
  List<Object?> get props => [frameCount];
}

class AgingIntervalChanged extends SimulationEvent {
  const AgingIntervalChanged(this.interval);
  final int interval;

  @override
  List<Object?> get props => [interval];
}

class PresetApplied extends SimulationEvent {
  const PresetApplied(this.preset);
  final AppPagePreset preset;

  @override
  List<Object?> get props => [preset];
}

class RandomSequenceGenerated extends SimulationEvent {
  const RandomSequenceGenerated({this.length = 14});
  final int length;

  @override
  List<Object?> get props => [length];
}

class CustomSequenceSubmitted extends SimulationEvent {
  const CustomSequenceSubmitted(this.sequence);
  final List<String> sequence;

  @override
  List<Object?> get props => [sequence];
}

class ExplanationModeToggled extends SimulationEvent {
  const ExplanationModeToggled(this.isTechnical);
  final bool isTechnical;

  @override
  List<Object?> get props => [isTechnical];
}

class StepForwardRequested extends SimulationEvent {
  const StepForwardRequested();
}

class StepBackwardRequested extends SimulationEvent {
  const StepBackwardRequested();
}

class JumpToStepRequested extends SimulationEvent {
  const JumpToStepRequested(this.stepIndex);
  final int stepIndex;

  @override
  List<Object?> get props => [stepIndex];
}

class PlayPauseToggled extends SimulationEvent {
  const PlayPauseToggled();
}

class PlaybackSpeedChanged extends SimulationEvent {
  const PlaybackSpeedChanged(this.stepsPerSecond);
  final double stepsPerSecond;

  @override
  List<Object?> get props => [stepsPerSecond];
}

class SimulationResetRequested extends SimulationEvent {
  const SimulationResetRequested();
}

class HistoryLogCleared extends SimulationEvent {
  const HistoryLogCleared();
}
class ThemeModeChanged extends SimulationEvent {
  const ThemeModeChanged(this.themeMode);
  final AppThemeMode themeMode;

  @override
  List<Object?> get props => [themeMode];
}