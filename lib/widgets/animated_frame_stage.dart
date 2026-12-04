import 'package:flutter/material.dart';
import '../bloc/simulation_state.dart';
import '../models/page_frame.dart';
import '../theme/neo_brutalist_theme.dart';
import 'neo_brutalist_container.dart';

class AnimatedFrameStage extends StatelessWidget {
  const AnimatedFrameStage({super.key, required this.state});

  final SimulationState state;

  @override
  Widget build(BuildContext context) {
    final step = state.currentStep;
    final frames = state.displayedFrames;
    final accentColor = Theme.of(context).colorScheme.primary;
    final accentSoftColor = Theme.of(context).colorScheme.primaryContainer;

    // Deliberate 950ms base transition scaled smoothly by playback speed
    final speedMultiplier = state.stepsPerSecond.clamp(0.5, 4.0);
    final animMs = (950 / speedMultiplier).round().clamp(320, 1900);
    final animDuration = Duration(milliseconds: animMs);

    return NeoCard(
      color: NeoColors.cardSurface,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 10,
            runSpacing: 8,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 10,
                runSpacing: 8,
                children: [
                  Text(
                    'PHYSICAL MEMORY FRAMES',
                    style: monoStyle(fontSize: 12, fontWeight: FontWeight.w900),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: accentSoftColor,
                      borderRadius: BorderRadius.circular(5),
                      border: Border.all(color: NeoColors.inkBlack, width: 1.5),
                    ),
                    child: Text(
                      'IN -> RAM -> EVICTED',
                      style: monoStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w800,
                        color: NeoColors.inkBlack,
                      ),
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _TransferChip(
                    direction: 'IN',
                    processName: step?.requestedProcess ?? 'NONE',
                    bgColor: accentSoftColor,
                    accentColor: accentColor,
                    icon: Icons.login_rounded,
                  ),
                  _TransferChip(
                    direction: 'OUT',
                    processName: step?.evictedProcess ?? 'NONE',
                    bgColor: step?.evictedProcess != null
                        ? NeoColors.faultRedLight
                        : NeoColors.cardWell,
                    accentColor: step?.evictedProcess != null
                        ? NeoColors.faultRed
                        : NeoColors.inkMuted,
                    icon: Icons.logout_rounded,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 680;
              final gap = isMobile ? 12.0 : 16.0;

              final int cols;
              if (constraints.maxWidth >= 680) {
                cols = frames.length.clamp(2, 4);
              } else if (constraints.maxWidth >= 500) {
                cols = frames.length.clamp(1, 3);
              } else {
                cols = frames.length.clamp(1, 2);
              }

              final cardWidth =
                  (constraints.maxWidth - gap * (cols - 1)) / cols;

              final rawTargetIdx = step?.targetFrameIndex ?? 0;
              final targetIdx = frames.isEmpty
                  ? 0
                  : rawTargetIdx.clamp(0, frames.length - 1);
              final targetCol = targetIdx % cols;
              final targetRow = targetIdx ~/ cols;

              final estimatedCardHeight = isMobile ? 126.0 : 148.0;
              final laneHeight = isMobile ? 38.0 : 40.0;
              final targetCenterX =
                  targetCol * (cardWidth + gap) + (cardWidth / 2);
              final targetCenterY = laneHeight +
                  12.0 +
                  targetRow * (estimatedCardHeight + gap) +
                  34.0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          SizedBox(height: laneHeight + 12),
                          Wrap(
                            spacing: gap,
                            runSpacing: gap,
                            children: frames.map((frame) {
                              return SizedBox(
                                width: cardWidth,
                                child: _AnimatedFrameCard(
                                  frame: frame,
                                  stepIndex: state.currentStepIndex,
                                  animDuration: animDuration,
                                  accentColor: accentColor,
                                  accentSoftColor: accentSoftColor,
                                  compact: isMobile,
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                      if (step != null)
                        _IncomingMotionPill(
                          key: ValueKey(
                            'step_${state.currentStepIndex}_${step.requestedProcess}',
                          ),
                          processName: step.requestedProcess,
                          targetCenterX: targetCenterX,
                          targetCenterY: targetCenterY,
                          maxWidth: constraints.maxWidth,
                          duration: animDuration,
                          accentColor: accentColor,
                          isHit: step.isHit,
                          hasEviction: step.evictedProcess != null,
                        ),
                    ],
                  ),
                  if (step?.evictedProcess != null) ...[
                    const SizedBox(height: 12),
                    _EvictedVictimBanner(
                      key: ValueKey(
                        'evict_${state.currentStepIndex}_${step!.evictedProcess}',
                      ),
                      evictedProcess: step.evictedProcess!,
                      frameIndex: targetIdx,
                      duration: animDuration,
                    ),
                  ],
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _IncomingMotionPill extends StatelessWidget {
  const _IncomingMotionPill({
    super.key,
    required this.processName,
    required this.targetCenterX,
    required this.targetCenterY,
    required this.maxWidth,
    required this.duration,
    required this.accentColor,
    required this.isHit,
    required this.hasEviction,
  });

  final String processName;
  final double targetCenterX;
  final double targetCenterY;
  final double maxWidth;
  final Duration duration;
  final Color accentColor;
  final bool isHit;
  final bool hasEviction;

  @override
  Widget build(BuildContext context) {
    const pillWidth = 136.0;
    const pillHeight = 30.0;

    final endLeft = (targetCenterX - pillWidth / 2)
        .clamp(0.0, (maxWidth - pillWidth).clamp(0.0, double.infinity));
    final startLeft = (endLeft - 28.0)
        .clamp(0.0, (maxWidth - pillWidth).clamp(0.0, double.infinity));
    final endTop = (targetCenterY - pillHeight / 2).clamp(0.0, double.infinity);
    const startTop = 0.0;

    final statusTag = isHit ? 'HIT' : (hasEviction ? 'EVICT' : 'LOAD');

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: duration,
      curve: Curves.easeInOutCubic,
      builder: (context, t, child) {
        final left = startLeft + (endLeft - startLeft) * t;
        final top = startTop + (endTop - startTop) * t;
        final opacity = t < 0.2
            ? (t / 0.2)
            : (t > 0.88 ? ((1.0 - t) / 0.12).clamp(0.0, 1.0) : 1.0);
        final scale = 0.9 + 0.1 * Curves.decelerate.transform(t);

        return Positioned(
          left: left,
          top: top,
          child: IgnorePointer(
            child: Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: scale,
                child: child,
              ),
            ),
          ),
        );
      },
      child: Container(
        width: pillWidth,
        height: pillHeight,
        padding: const EdgeInsets.symmetric(horizontal: 9),
        decoration: BoxDecoration(
          color: accentColor,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: NeoColors.inkBlack, width: 2),
          boxShadow: NeoColors.hardShadowSm,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.arrow_downward_rounded,
              size: 13,
              color: NeoColors.inkBlack,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                processName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: monoStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: NeoColors.inkBlack,
                ),
              ),
            ),
            const SizedBox(width: 5),
            Text(
              statusTag,
              style: monoStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w900,
                color: NeoColors.inkBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EvictedVictimBanner extends StatelessWidget {
  const _EvictedVictimBanner({
    super.key,
    required this.evictedProcess,
    required this.frameIndex,
    required this.duration,
  });

  final String evictedProcess;
  final int frameIndex;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: (duration.inMilliseconds * 1.1).round()),
      curve: Curves.easeInOutCubic,
      builder: (context, t, child) {
        final slideDown = 14.0 * Curves.decelerate.transform(t);
        final fadeOut =
            t > 0.72 ? (1.0 - ((t - 0.72) / 0.28)).clamp(0.0, 1.0) : 1.0;
        return Opacity(
          opacity: fadeOut,
          child: Transform.translate(
            offset: Offset(0, slideDown),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: NeoColors.faultRedLight,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: NeoColors.inkBlack, width: 1.8),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.logout_rounded,
              size: 14,
              color: NeoColors.faultRed,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'EVICTED FROM F[$frameIndex]: $evictedProcess',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: monoStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: NeoColors.faultRed,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TransferChip extends StatelessWidget {
  const _TransferChip({
    required this.direction,
    required this.processName,
    required this.bgColor,
    required this.accentColor,
    required this.icon,
  });

  final String direction;
  final String processName;
  final Color bgColor;
  final Color accentColor;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      transitionBuilder: (child, anim) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeInOutCubic),
        child: FadeTransition(opacity: anim, child: child),
      ),
      child: Container(
        key: ValueKey('$direction-$processName'),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(color: NeoColors.inkBlack, width: 1.8),
          boxShadow: NeoColors.hardShadowSm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: NeoColors.inkBlack),
            const SizedBox(width: 5),
            Text(
              '$direction: $processName',
              style: monoStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: NeoColors.inkBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AnimatedFrameCard extends StatelessWidget {
  const _AnimatedFrameCard({
    required this.frame,
    required this.stepIndex,
    required this.animDuration,
    required this.accentColor,
    required this.accentSoftColor,
    this.compact = false,
  });

  final PageFrame frame;
  final int stepIndex;
  final Duration animDuration;
  final Color accentColor;
  final Color accentSoftColor;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    Color cardBg = NeoColors.cardWell;
    String badgeText = 'IDLE';
    Color badgeBg = NeoColors.cardSurface;
    Color badgeFg = NeoColors.inkMuted;

    if (frame.isHitThisStep) {
      cardBg = NeoColors.hitGreenLight;
      badgeText = 'HIT +1';
      badgeBg = NeoColors.hitGreen;
      badgeFg = NeoColors.pureWhite;
    } else if (frame.wasEvictedThisStep) {
      cardBg = NeoColors.faultRedLight;
      badgeText = 'EVICT';
      badgeBg = NeoColors.faultRed;
      badgeFg = NeoColors.pureWhite;
    } else if (frame.isInsertedThisStep) {
      cardBg = accentSoftColor;
      badgeText = 'LOAD';
      badgeBg = accentColor;
      badgeFg = NeoColors.inkBlack;
    } else if (frame.isNextVictimCandidate) {
      cardBg = NeoColors.accentAmberLight;
      badgeText = 'VICTIM?';
      badgeBg = NeoColors.accentAmber;
      badgeFg = NeoColors.inkBlack;
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey(
        'frame_${stepIndex}_${frame.frameIndex}_${frame.processName}',
      ),
      duration: animDuration,
      curve: Curves.easeInOutCubic,
      tween: Tween<double>(begin: 0.0, end: 1.0),
      builder: (context, t, child) {
        final double scale;
        if (frame.isHitThisStep) {
          // Settle after the incoming pill reaches the card (t > 0.65)
          if (t < 0.65) {
            scale = 1.0;
          } else {
            final pulseT = ((t - 0.65) / 0.35).clamp(0.0, 1.0);
            scale = pulseT < 0.5
                ? (1.0 + 0.04 * (pulseT / 0.5))
                : (1.04 - 0.04 * ((pulseT - 0.5) / 0.5));
          }
        } else if (frame.isInsertedThisStep) {
          scale = 0.97 + 0.03 * Curves.decelerate.transform(t);
        } else {
          scale = 1.0;
        }

        return Transform.scale(scale: scale, child: child);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 280),
        padding: EdgeInsets.all(compact ? 14 : 16),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: NeoColors.inkBlack,
            width: (frame.isHitThisStep ||
                    frame.isInsertedThisStep ||
                    frame.isNextVictimCandidate)
                ? 2.4
                : 2.0,
          ),
          boxShadow: NeoColors.hardShadowSm,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'F[${frame.frameIndex}]',
                  style: monoStyle(
                    fontSize: compact ? 10.5 : 11.5,
                    fontWeight: FontWeight.w900,
                    color: NeoColors.inkBlack,
                  ),
                ),
                TweenAnimationBuilder<double>(
                  key: ValueKey(
                    'badge_${stepIndex}_${frame.frameIndex}_$badgeText',
                  ),
                  duration: animDuration,
                  curve: Curves.easeInOutCubic,
                  tween: Tween<double>(
                    begin: frame.isHitThisStep ? 0.8 : 0.95,
                    end: 1.0,
                  ),
                  builder: (context, s, badgeChild) =>
                      Transform.scale(scale: s, child: badgeChild),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: compact ? 6 : 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: badgeBg,
                      borderRadius: BorderRadius.circular(4),
                      border:
                          Border.all(color: NeoColors.inkBlack, width: 1.4),
                    ),
                    child: Text(
                      badgeText,
                      style: monoStyle(
                        fontSize: compact ? 9 : 9.5,
                        fontWeight: FontWeight.w900,
                        color: badgeFg,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: compact ? 10 : 12),
            AnimatedSwitcher(
              duration: animDuration,
              switchInCurve: Curves.easeInOutCubic,
              switchOutCurve: Curves.easeInOutCubic,
              transitionBuilder: (child, animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: frame.wasEvictedThisStep
                          ? const Offset(0, 0.22)
                          : const Offset(0, -0.22),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: Container(
                key: ValueKey(
                  'proc_${stepIndex}_${frame.frameIndex}_${frame.processName ?? "empty"}',
                ),
                width: double.infinity,
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 8 : 10,
                  vertical: compact ? 8 : 10,
                ),
                decoration: BoxDecoration(
                  color: NeoColors.cardSurface,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: NeoColors.inkBlack, width: 1.8),
                ),
                child: Row(
                  children: [
                    Icon(
                      frame.isEmpty
                          ? Icons.crop_free_rounded
                          : Icons.terminal_rounded,
                      size: compact ? 14 : 16,
                      color: NeoColors.inkBlack,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        frame.processName ?? 'EMPTY',
                        overflow: TextOverflow.ellipsis,
                        style: monoStyle(
                          fontSize: compact ? 10.5 : 12.5,
                          fontWeight: FontWeight.w900,
                          color: frame.isEmpty
                              ? NeoColors.inkMuted
                              : NeoColors.inkBlack,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: compact ? 10 : 12),
            AnimatedSwitcher(
              duration: animDuration,
              switchInCurve: Curves.easeInOutCubic,
              switchOutCurve: Curves.easeInOutCubic,
              child: !frame.isEmpty
                  ? Wrap(
                      key: ValueKey(
                        'meta_${stepIndex}_${frame.frameIndex}_${frame.frequency}',
                      ),
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: 8,
                      spacing: 10,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: compact ? 7 : 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: NeoColors.cardSurface,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: NeoColors.inkBlack,
                              width: 1.4,
                            ),
                          ),
                          child: Text(
                            'F:${frame.frequency}${frame.wasAgedThisStep ? "~" : ""}',
                            style: monoStyle(
                              fontSize: compact ? 9.5 : 10.5,
                              fontWeight: FontWeight.w900,
                              color: NeoColors.inkBlack,
                            ),
                          ),
                        ),
                        Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          children: [
                            Text(
                              'I@${frame.loadedAtStep + 1}',
                              style: monoStyle(
                                fontSize: compact ? 9 : 10,
                                fontWeight: FontWeight.w700,
                                color: NeoColors.inkMuted,
                              ),
                            ),
                            Text(
                              'U@${frame.lastUsedStep + 1}',
                              style: monoStyle(
                                fontSize: compact ? 9 : 10,
                                fontWeight: FontWeight.w700,
                                color: NeoColors.inkMuted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    )
                  : Text(
                      key: ValueKey('empty_${stepIndex}_${frame.frameIndex}'),
                      compact ? 'Awaiting...' : 'Awaiting incoming process page...',
                      overflow: TextOverflow.ellipsis,
                      style: monoStyle(
                        fontSize: compact ? 9 : 10,
                        fontWeight: FontWeight.w600,
                        color: NeoColors.inkMuted,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}