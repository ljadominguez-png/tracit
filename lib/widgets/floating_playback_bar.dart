import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/simulation_bloc.dart';
import '../bloc/simulation_event.dart';
import '../bloc/simulation_state.dart';
import '../theme/neo_brutalist_theme.dart';
import 'neo_brutalist_container.dart';

class FloatingPlaybackBar extends StatefulWidget {
  const FloatingPlaybackBar({super.key, required this.state});

  final SimulationState state;

  @override
  State<FloatingPlaybackBar> createState() => _FloatingPlaybackBarState();
}

class _FloatingPlaybackBarState extends State<FloatingPlaybackBar> {
  bool _speedOpen = false;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SimulationBloc>();
    final state = widget.state;
    final stepText = state.steps.isEmpty
        ? '0/0'
        : '${state.currentStepIndex + 1}/${state.steps.length}';

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: Material(
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                alignment: Alignment.bottomCenter,
                child: _speedOpen
                    ? Container(
                        width: 316,
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: NeoColors.cardSurface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: NeoColors.inkBlack,
                            width: 2.5,
                          ),
                          boxShadow: NeoColors.hardShadowMd,
                        ),
                        child: Row(
                          children: [
                            Text(
                              'SPEED ${state.stepsPerSecond.toStringAsFixed(1)}x',
                              style: monoStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w900,
                                color: NeoColors.inkBlack,
                              ),
                            ),
                            Expanded(
                              child: Slider(
                                value: state.stepsPerSecond,
                                min: 0.5,
                                max: 4.0,
                                divisions: 7,
                                activeColor: NeoColors.fedoraBlue,
                                onChanged: (v) =>
                                    bloc.add(PlaybackSpeedChanged(v)),
                              ),
                            ),
                          ],
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: NeoColors.cardSurface,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: NeoColors.inkBlack, width: 2.5),
                  boxShadow: NeoColors.hardShadowMd,
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: NeoColors.cardWell,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: NeoColors.inkBlack,
                            width: 1.5,
                          ),
                        ),
                        child: Text(
                          stepText,
                          style: monoStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w900,
                            color: NeoColors.fedoraBlue,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      NeoPillButton(
                        label: 'RST',
                        compact: true,
                        onPressed: () =>
                            bloc.add(const SimulationResetRequested()),
                      ),
                      const SizedBox(width: 5),
                      NeoPillButton(
                        label: 'PREV',
                        compact: true,
                        onPressed: state.canStepBack
                            ? () => bloc.add(const StepBackwardRequested())
                            : null,
                      ),
                      const SizedBox(width: 5),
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
                      const SizedBox(width: 5),
                      NeoPillButton(
                        label: 'NEXT',
                        compact: true,
                        onPressed: state.canStepForward
                            ? () => bloc.add(const StepForwardRequested())
                            : null,
                      ),
                      const SizedBox(width: 5),
                      InkWell(
                        onTap: () => setState(() => _speedOpen = !_speedOpen),
                        borderRadius: BorderRadius.circular(999),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _speedOpen
                                ? NeoColors.accentAmber
                                : NeoColors.cardWell,
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: NeoColors.inkBlack,
                              width: 2,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.speed_rounded,
                                size: 13,
                                color: NeoColors.inkBlack,
                              ),
                              const SizedBox(width: 3),
                              Icon(
                                _speedOpen
                                    ? Icons.keyboard_arrow_down_rounded
                                    : Icons.keyboard_arrow_up_rounded,
                                size: 14,
                                color: NeoColors.inkBlack,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}