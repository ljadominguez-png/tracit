import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/simulation_bloc.dart';
import '../bloc/simulation_event.dart';
import '../bloc/simulation_state.dart';
import '../theme/neo_brutalist_theme.dart';
import 'neo_brutalist_container.dart';

class ExplanationBanner extends StatelessWidget {
  const ExplanationBanner({super.key, required this.state});

  final SimulationState state;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<SimulationBloc>();
    final step = state.currentStep;

    final Color statusBg;
    final Color statusFg;
    final String statusLabel;

    if (step == null) {
      statusBg = NeoColors.cardWell;
      statusFg = NeoColors.inkBlack;
      statusLabel = 'READY // STEP 0 OF ${state.steps.length}';
    } else if (step.isHit) {
      statusBg = NeoColors.hitGreenLight;
      statusFg = NeoColors.hitGreen;
      statusLabel = 'PAGE HIT // STEP ${step.stepIndex + 1} OF ${state.steps.length}';
    } else if (step.evictedProcess != null) {
      statusBg = NeoColors.faultRedLight;
      statusFg = NeoColors.faultRed;
      statusLabel = 'FAULT + EVICTION // STEP ${step.stepIndex + 1} OF ${state.steps.length}';
    } else {
      statusBg = NeoColors.accentAmberLight;
      statusFg = NeoColors.inkBlack;
      statusLabel = 'COLD PAGE FAULT // STEP ${step.stepIndex + 1} OF ${state.steps.length}';
    }

    final explanationText = step == null
        ? 'Press NEXT or PLAY to step through the ${state.variant.title} simulation.'
        : (state.isTechnicalExplanation
            ? step.technicalExplanation
            : step.plainExplanation);

    return NeoCard(
      color: NeoColors.cardSurface,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            spacing: 12,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusBg,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: NeoColors.inkBlack, width: 2),
                    ),
                    child: Text(
                      statusLabel,
                      style: monoStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        color: statusFg,
                      ),
                    ),
                  ),
                  if (step?.agingTriggered == true) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: NeoColors.accentAmber,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: NeoColors.inkBlack, width: 2),
                      ),
                      child: Text(
                        'AGING DECAY',
                        style: monoStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              // Tactile Plain English vs Technical Toggle
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: NeoColors.cardWell,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: NeoColors.inkBlack, width: 2.2),
                  boxShadow: NeoColors.hardShadowSm,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _ModeToggleOption(
                      label: 'Plain English',
                      icon: Icons.chat_bubble_outline_rounded,
                      active: !state.isTechnicalExplanation,
                      onTap: () =>
                          bloc.add(const ExplanationModeToggled(false)),
                    ),
                    const SizedBox(width: 4),
                    _ModeToggleOption(
                      label: 'Technical',
                      icon: Icons.terminal_rounded,
                      active: state.isTechnicalExplanation,
                      onTap: () => bloc.add(const ExplanationModeToggled(true)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, anim) => FadeTransition(
              opacity: anim,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.08),
                  end: Offset.zero,
                ).animate(anim),
                child: child,
              ),
            ),
            child: Container(
              key: ValueKey(
                  '${state.currentStepIndex}-${state.isTechnicalExplanation}'),
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: NeoColors.cardWell,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: NeoColors.inkBlack, width: 2),
              ),
              child: Text(
                explanationText,
                style: state.isTechnicalExplanation
                    ? monoStyle(fontSize: 12.5, fontWeight: FontWeight.w700)
                    : const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        height: 1.4,
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeToggleOption extends StatelessWidget {
  const _ModeToggleOption({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
        decoration: BoxDecoration(
          color: active ? NeoColors.inkBlack : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 13,
              color: active ? NeoColors.pureWhite : NeoColors.inkBlack,
            ),
            const SizedBox(width: 5),
            Text(
              label,
              style: monoStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: active ? NeoColors.pureWhite : NeoColors.inkBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}