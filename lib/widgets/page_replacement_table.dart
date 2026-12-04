import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/simulation_bloc.dart';
import '../bloc/simulation_event.dart';
import '../bloc/simulation_state.dart';
import '../theme/neo_brutalist_theme.dart';
import 'neo_brutalist_container.dart';

class _MatrixDragScrollBehavior extends MaterialScrollBehavior {
  const _MatrixDragScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => const {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.stylus,
      };
}

class PageReplacementTable extends StatefulWidget {
  const PageReplacementTable({super.key, required this.state});

  final SimulationState state;

  @override
  State<PageReplacementTable> createState() => _PageReplacementTableState();
}

class _PageReplacementTableState extends State<PageReplacementTable> {
  final ScrollController _horizontalController = ScrollController();

  @override
  void dispose() {
    _horizontalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.state.steps;
    final currentIdx = widget.state.currentStepIndex;
    final bloc = context.read<SimulationBloc>();
    final isDesktop = MediaQuery.sizeOf(context).width >= 820;
    final accentColor = Theme.of(context).colorScheme.primary;
    final accentSoftColor = Theme.of(context).colorScheme.primaryContainer;

    return NeoCard(
      color: NeoColors.cardSurface,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'PAGE REPLACEMENT TRACE MATRIX',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: monoStyle(fontSize: 12, fontWeight: FontWeight.w900),
                ),
              ),
              if (isDesktop)
                Text(
                  'CLICK ANY COLUMN TO INSPECT · SCROLL ->',
                  style: monoStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: NeoColors.inkMuted,
                  ),
                )
              else
                Text(
                  'SCROLL ->',
                  style: monoStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: NeoColors.inkMuted,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          if (steps.isEmpty)
            Text(
              'No process references queued.',
              style: monoStyle(fontSize: 12, color: NeoColors.inkMuted),
            )
          else
            ScrollConfiguration(
              behavior: const _MatrixDragScrollBehavior(),
              child: Scrollbar(
                controller: _horizontalController,
                thumbVisibility: true,
                trackVisibility: true,
                thickness: 8,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SingleChildScrollView(
                    controller: _horizontalController,
                    scrollDirection: Axis.horizontal,
                    child: DataTable(
                      headingRowHeight: 42,
                      dataRowMinHeight: 42,
                      dataRowMaxHeight: 46,
                      columnSpacing: 12,
                      horizontalMargin: 10,
                      border: TableBorder.all(
                        color: NeoColors.inkBlack,
                        width: 2,
                      ),
                      columns: [
                        DataColumn(
                          label: Text(
                            'FRAME / REF',
                            style: monoStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        ...List.generate(steps.length, (i) {
                          final isSelected = i == currentIdx;
                          return DataColumn(
                            label: InkWell(
                              onTap: () => bloc.add(JumpToStepRequested(i)),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? accentColor
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(4),
                                  border: isSelected
                                      ? Border.all(
                                          color: NeoColors.inkBlack,
                                          width: 1.5,
                                        )
                                      : null,
                                ),
                                child: Text(
                                  '${i + 1}:${steps[i].requestedProcess}',
                                  style: monoStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w900,
                                    color: NeoColors.inkBlack,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ],
                      rows: [
                        ...List.generate(widget.state.frameCount, (fIdx) {
                          return DataRow(
                            cells: [
                              DataCell(
                                Text(
                                  'F[$fIdx]',
                                  style: monoStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: NeoColors.inkBlack,
                                  ),
                                ),
                              ),
                              ...List.generate(steps.length, (sIdx) {
                                final slot = steps[sIdx].frames[fIdx];
                                final isSelected = sIdx == currentIdx;
                                final isEvaluated = sIdx <= currentIdx;
                                return DataCell(
                                  onTap: () =>
                                      bloc.add(JumpToStepRequested(sIdx)),
                                  Container(
                                    alignment: Alignment.center,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? accentSoftColor
                                          : (isEvaluated
                                              ? NeoColors.cardWell
                                              : Colors.transparent),
                                      borderRadius: BorderRadius.circular(4),
                                    ),
                                    child: Text(
                                      slot.isEmpty
                                          ? '—'
                                          : '${slot.processName} (${slot.frequency})',
                                      style: monoStyle(
                                        fontSize: 10.5,
                                        fontWeight: (slot.isHitThisStep ||
                                                slot.isInsertedThisStep)
                                            ? FontWeight.w900
                                            : FontWeight.w600,
                                        color: isEvaluated
                                            ? NeoColors.inkBlack
                                            : NeoColors.inkMuted,
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          );
                        }),
                        DataRow(
                          cells: [
                            DataCell(
                              Text(
                                'OUTCOME',
                                style: monoStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            ...List.generate(steps.length, (sIdx) {
                              final st = steps[sIdx];
                              final isEvaluated = sIdx <= currentIdx;
                              return DataCell(
                                Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: !isEvaluated
                                          ? NeoColors.cardWell
                                          : (st.isHit
                                              ? NeoColors.hitGreenLight
                                              : NeoColors.faultRedLight),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: NeoColors.inkBlack,
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Text(
                                      st.isHit ? 'HIT' : 'FAULT',
                                      style: monoStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w900,
                                        color: !isEvaluated
                                            ? NeoColors.inkMuted
                                            : (st.isHit
                                                ? NeoColors.hitGreen
                                                : NeoColors.faultRed),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}