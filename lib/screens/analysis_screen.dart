import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/simulation_bloc.dart';
import '../bloc/simulation_event.dart';
import '../bloc/simulation_state.dart';
import '../theme/neo_brutalist_theme.dart';
import '../widgets/neo_brutalist_container.dart';

class AnalysisScreen extends StatelessWidget {
  const AnalysisScreen({super.key, required this.state});

  final SimulationState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SimulationBloc>();
    final step = state.currentStep;
    final isDesktop = MediaQuery.sizeOf(context).width >= 820;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Telemetry KPI Grid
          NeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
  alignment: WrapAlignment.spaceBetween,
  crossAxisAlignment: WrapCrossAlignment.center,
  spacing: 8,
  runSpacing: 6,
  children: [
    Text(
      'SIMULATION TELEMETRY',
      style: monoStyle(
        fontSize: 13,
        fontWeight: FontWeight.w900,
      ),
    ),
    Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: NeoColors.cardWell,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: NeoColors.inkBlack, width: 1.5),
      ),
      child: Text(
        'EVALUATED ${state.totalReferencesEvaluated} / ${state.steps.length}',
        style: monoStyle(
          fontSize: 10,
          fontWeight: FontWeight.w900,
        ),
      ),
    ),
  ],
),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const gap = 10.0;
                    final cols = constraints.maxWidth >= 820
                        ? 4
                        : (constraints.maxWidth >= 460 ? 2 : 1);
                    final tileWidth =
                        (constraints.maxWidth - gap * (cols - 1)) / cols;

                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: [
                        _TelemetryTile(
                          width: tileWidth,
                          label: 'HIT RATE',
                          value: '${state.hitRatePercent.toStringAsFixed(1)}%',
                          subtext: '${state.totalHits} cache hits',
                          bgColor: NeoColors.hitGreenLight,
                          valueColor: NeoColors.hitGreen,
                        ),
                        _TelemetryTile(
                          width: tileWidth,
                          label: 'FAULT / MISS RATE',
                          value:
                              '${state.faultRatePercent.toStringAsFixed(1)}%',
                          subtext: '${state.totalFaults} page faults',
                          bgColor: NeoColors.faultRedLight,
                          valueColor: NeoColors.faultRed,
                        ),
                        _TelemetryTile(
                          width: tileWidth,
                          label: 'VICTIM EVICTIONS',
                          value: '${state.totalEvictions}',
                          subtext: '${state.frameCount} active RAM frames',
                          bgColor: NeoColors.accentAmberLight,
                          valueColor: NeoColors.inkBlack,
                        ),
                        _TelemetryTile(
                          width: tileWidth,
                          label: 'TIE-BREAKS / AGING',
                          value:
                              '${state.tieBreakerCount} / ${state.agingCycleCount}',
                          subtext: state.variant.shortLabel,
                          bgColor: NeoColors.fedoraBlueLight,
                          valueColor: NeoColors.fedoraBlue,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 2. Active Step LFU Decision Breakdown
          NeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'LFU DECISION & FRAME CANDIDATE BREAKDOWN',
                  style: monoStyle(fontSize: 13, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: NeoColors.cardWell,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: NeoColors.inkBlack, width: 2),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step == null
                            ? 'No step selected yet.'
                            : 'STEP ${step.stepIndex + 1} · REQUESTED: ${step.requestedProcess}',
                        style: monoStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w900,
                          color: NeoColors.fedoraBlue,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        step?.decisionReason ??
                            'Advance a step on the Simulate tab to inspect LFU victim scoring.',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Rule: ${state.variant.technicalRule}',
                        style: monoStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: NeoColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: state.displayedFrames.map((frame) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: frame.isNextVictimCandidate
                            ? NeoColors.accentAmberLight
                            : NeoColors.cardWell,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: NeoColors.inkBlack, width: 2),
                      ),
                      child: Text(
                        frame.isEmpty
                            ? 'Frame[${frame.frameIndex}]: EMPTY'
                            : 'Frame[${frame.frameIndex}]: ${frame.processName} · '
                                  'freq=${frame.frequency} · in@${frame.loadedAtStep + 1} · used@${frame.lastUsedStep + 1}'
                                  '${frame.isNextVictimCandidate ? " [NEXT VICTIM]" : ""}',
                        style: monoStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 3. Structured History Log
          NeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        'EXECUTION HISTORY LOG (${state.historyLog.length})',
                        style: monoStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    NeoPillButton(
                      label: 'CLEAR LOG',
                      icon: Icons.delete_sweep_rounded,
                      compact: true,
                      backgroundColor: state.historyLog.isEmpty
                          ? NeoColors.cardWell
                          : NeoColors.faultRedLight,
                      onPressed: state.historyLog.isEmpty
                          ? null
                          : () => bloc.add(const HistoryLogCleared()),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (state.historyLog.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'History log cleared. Step or run a simulation to record events.',
                      style: monoStyle(fontSize: 12, color: NeoColors.inkMuted),
                    ),
                  )
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.historyLog.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 8),
                    itemBuilder: (context, idx) {
                      final entry = state.historyLog[idx];
                      final hh = entry.timestamp.hour.toString().padLeft(
                        2,
                        '0',
                      );
                      final mm = entry.timestamp.minute.toString().padLeft(
                        2,
                        '0',
                      );
                      final ss = entry.timestamp.second.toString().padLeft(
                        2,
                        '0',
                      );

                      return Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: NeoColors.cardWell,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: NeoColors.inkBlack,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: entry.isHit
                                    ? NeoColors.hitGreenLight
                                    : NeoColors.faultRedLight,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: NeoColors.inkBlack,
                                  width: 1.5,
                                ),
                              ),
                              child: Text(
                                entry.isHit ? 'HIT' : 'FAULT',
                                style: monoStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: entry.isHit
                                      ? NeoColors.hitGreen
                                      : NeoColors.faultRed,
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '[$hh:$mm:$ss] Step #${entry.stepNumber} · '
                                    '${entry.variant.shortLabel} · '
                                    '${entry.requestedProcess} → Frame[${entry.frameIndex}]'
                                    '${entry.evictedProcess != null ? " (evicted ${entry.evictedProcess})" : ""}',
                                    style: monoStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    entry.detail,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: NeoColors.inkMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TelemetryTile extends StatelessWidget {
  const _TelemetryTile({
    required this.width,
    required this.label,
    required this.value,
    required this.subtext,
    required this.bgColor,
    required this.valueColor,
  });

  final double width;
  final String label;
  final String value;
  final String subtext;
  final Color bgColor;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: NeoColors.inkBlack, width: 2.2),
        boxShadow: NeoColors.hardShadowSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: monoStyle(
              fontSize: 10,
              fontWeight: FontWeight.w900,
              color: NeoColors.inkBlack,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: monoStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtext,
            style: monoStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w700,
              color: NeoColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}
