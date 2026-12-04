import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tracit/algorithms/app_page_generators.dart';
import '../algorithms/lfu_engine.dart';
import '../bloc/simulation_bloc.dart';
import '../bloc/simulation_event.dart';
import '../bloc/simulation_state.dart';
import '../models/lfu_variant.dart';
import '../theme/neo_brutalist_theme.dart';
import 'neo_brutalist_container.dart';

class ControlSetupPane extends StatefulWidget {
  const ControlSetupPane({
    super.key,
    required this.state,
    this.showPlaybackControls = true,
  });
  final bool showPlaybackControls;
  final SimulationState state;

  @override
  State<ControlSetupPane> createState() => _ControlSetupPaneState();
}

class _ControlSetupPaneState extends State<ControlSetupPane> {
  String? _selectedAppToAppend;

  @override
  void initState() {
    super.initState();
    _selectedAppToAppend = AppPageGenerator.processCatalog.first;
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SimulationBloc>();
    final state = widget.state;

    return NeoCard(
      color: NeoColors.cardSurface,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. LFU Algorithm Variant Selector
          _SectionHeader(
            title: '01 // LFU VARIANT',
            badge: state.variant.shortLabel,
          ),
          const SizedBox(height: 8),
          ...LfuVariant.values.map((variant) {
            final selected = state.variant == variant;
            return Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: InkWell(
                onTap: () => bloc.add(VariantChanged(variant)),
                borderRadius: BorderRadius.circular(6),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: selected
                        ? NeoColors.fedoraBlueLight
                        : NeoColors.cardWell,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: NeoColors.inkBlack,
                      width: selected ? 2.5 : 1.8,
                    ),
                    boxShadow: selected ? NeoColors.hardShadowSm : const [],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            selected
                                ? Icons.radio_button_checked
                                : Icons.radio_button_off,
                            size: 15,
                            color: selected
                                ? NeoColors.fedoraBlue
                                : NeoColors.inkBlack,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              variant.title,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        variant.summary,
                        style: const TextStyle(
                          fontSize: 11,
                          height: 1.3,
                          color: NeoColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          if (state.variant == LfuVariant.lfuAging) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: NeoColors.accentAmberLight,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: NeoColors.inkBlack, width: 2),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'AGING DECAY INTERVAL',
                        style: monoStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'EVERY ${state.agingInterval} STEPS',
                        style: monoStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: NeoColors.fedoraBlue,
                        ),
                      ),
                    ],
                  ),
                  Slider(
                    value: state.agingInterval.toDouble(),
                    min: 2,
                    max: 8,
                    divisions: 6,
                    activeColor: NeoColors.fedoraBlue,
                    onChanged: (v) => bloc.add(AgingIntervalChanged(v.round())),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // 2. Physical Frame Slots Config
          _SectionHeader(
            title: '02 // FRAME CAPACITY',
            badge: '${state.frameCount} SLOTS [0..${state.frameCount - 1}]',
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              NeoPillButton(
                label: '−',
                compact: true,
                onPressed: state.frameCount > LfuEngine.minFrames
                    ? () => bloc.add(FrameCountChanged(state.frameCount - 1))
                    : null,
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: NeoColors.cardWell,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: NeoColors.inkBlack, width: 2),
                    ),
                    child: Text(
                      '${state.frameCount} PHYSICAL FRAMES',
                      style: monoStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
              NeoPillButton(
                label: '+',
                compact: true,
                onPressed: state.frameCount < LfuEngine.maxFrames
                    ? () => bloc.add(FrameCountChanged(state.frameCount + 1))
                    : null,
              ),
            ],
          ),

          const SizedBox(height: 14),

          // 3. App-Named Process Workload Generator & Presets
          _SectionHeader(
            title: '03 // APP PROCESS STREAM',
            badge: '${state.sequence.length} REFS',
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              ...AppPageGenerator.presets.map(
                (preset) => NeoPillButton(
                  label: preset.name,
                  compact: true,
                  isActive: state.activePresetName == preset.name,
                  onPressed: () => bloc.add(PresetApplied(preset)),
                ),
              ),
              NeoPillButton(
                label: 'Re-Randomize Apps',
                icon: Icons.casino_rounded,
                compact: true,
                backgroundColor: NeoColors.accentAmber,
                onPressed: () =>
                    bloc.add(const RandomSequenceGenerated(length: 14)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          // Append individual app process chip
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: NeoColors.cardWell,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: NeoColors.inkBlack, width: 2),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedAppToAppend,
                      isExpanded: true,
                      style: monoStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                      items: AppPageGenerator.processCatalog
                          .map(
                            (app) => DropdownMenuItem(
                              value: app,
                              child: Text(app, overflow: TextOverflow.ellipsis),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedAppToAppend = val);
                        }
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              NeoPillButton(
                label: 'ADD',
                icon: Icons.add,
                compact: true,
                onPressed: _selectedAppToAppend == null
                    ? null
                    : () {
                        final updated = [
                          ...state.sequence,
                          _selectedAppToAppend!,
                        ];
                        bloc.add(CustomSequenceSubmitted(updated));
                      },
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: NeoColors.cardWell,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: NeoColors.inkBlack, width: 2),
            ),
            child: Wrap(
              spacing: 5,
              runSpacing: 5,
              children: state.sequence.asMap().entries.map((entry) {
                final idx = entry.key;
                final app = entry.value;
                final isCurrent = idx == state.currentStepIndex;
                return InkWell(
                  onTap: () => bloc.add(JumpToStepRequested(idx)),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isCurrent
                          ? NeoColors.fedoraBlue
                          : NeoColors.cardSurface,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: NeoColors.inkBlack, width: 1.5),
                    ),
                    child: Text(
                      '${idx + 1}:$app',
                      style: monoStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: isCurrent
                            ? NeoColors.pureWhite
                            : NeoColors.inkBlack,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          const SizedBox(height: 14),

          if (widget.showPlaybackControls) ...[
            const SizedBox(height: 14),

            // 4. Transport Controls (PC / Desktop only)
            _SectionHeader(
              title: '04 // PLAYBACK TRANSPORT',
              badge: '${state.stepsPerSecond.toStringAsFixed(1)}x',
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                NeoPillButton(
                  label: 'RST',
                  icon: Icons.restart_alt_rounded,
                  compact: true,
                  onPressed: () => bloc.add(const SimulationResetRequested()),
                ),
                NeoPillButton(
                  label: 'PREV',
                  icon: Icons.skip_previous_rounded,
                  compact: true,
                  onPressed: state.canStepBack
                      ? () => bloc.add(const StepBackwardRequested())
                      : null,
                ),
                NeoPillButton(
                  label: state.isPlaying ? 'PAUSE' : 'PLAY',
                  icon: state.isPlaying
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  compact: true,
                  isActive: true,
                  onPressed: state.steps.isEmpty
                      ? null
                      : () => bloc.add(const PlayPauseToggled()),
                ),
                NeoPillButton(
                  label: 'NEXT',
                  icon: Icons.skip_next_rounded,
                  compact: true,
                  onPressed: state.canStepForward
                      ? () => bloc.add(const StepForwardRequested())
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                Text(
                  'SPEED',
                  style: monoStyle(fontSize: 10, color: NeoColors.inkMuted),
                ),
                Expanded(
                  child: Slider(
                    value: state.stepsPerSecond,
                    min: 0.5,
                    max: 4.0,
                    divisions: 7,
                    activeColor: NeoColors.fedoraBlue,
                    onChanged: (v) => bloc.add(PlaybackSpeedChanged(v)),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, required this.badge});

  final String title;
  final String badge;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: monoStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: NeoColors.inkBlack,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
          decoration: BoxDecoration(
            color: NeoColors.cardWell,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: NeoColors.inkBlack, width: 1.5),
          ),
          child: Text(
            badge,
            style: monoStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: NeoColors.fedoraBlue,
            ),
          ),
        ),
      ],
    );
  }
}
