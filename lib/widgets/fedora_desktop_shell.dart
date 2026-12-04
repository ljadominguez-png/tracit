import 'package:flutter/material.dart';
import '../bloc/simulation_event.dart';
import '../theme/neo_brutalist_theme.dart';

class FedoraDesktopShell extends StatelessWidget {
  const FedoraDesktopShell({
    super.key,
    required this.activeSection,
    required this.onSectionSelected,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.activeVariantLabel,
    required this.stepBadge,
    required this.child,
  });

  final AppSection activeSection;
  final ValueChanged<AppSection> onSectionSelected;
  final AppThemeMode themeMode;
  final ValueChanged<AppThemeMode> onThemeModeChanged;
  final String activeVariantLabel;
  final String stepBadge;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final isCompact = screenWidth < 820;

    return Scaffold(
      backgroundColor: themeMode.backdropColor,
      body: CustomPaint(
        painter: _DoodleBackdropPainter(themeMode: themeMode),
        child: SafeArea(
          child: Column(
            children: [
              _FedoraTopPanel(
                activeVariantLabel: activeVariantLabel,
                stepBadge: stepBadge,
                themeMode: themeMode,
                isCompact: isCompact,
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    isCompact ? 10 : 20,
                    isCompact ? 10 : 14,
                    isCompact ? 10 : 20,
                    isCompact ? 10 : 16,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1460),
                      child: Container(
                        decoration: BoxDecoration(
                          color: NeoColors.windowShellBg,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: NeoColors.inkBlack,
                            width: 3,
                          ),
                          boxShadow: NeoColors.hardShadowLg,
                        ),
                        child: Column(
                          children: [
                            _WindowTitleBar(
                              activeSection: activeSection,
                              onSectionSelected: onSectionSelected,
                              themeMode: themeMode,
                              onThemeModeChanged: onThemeModeChanged,
                              isCompact: isCompact,
                            ),
                            Expanded(
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(15),
                                ),
                                child: child,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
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

class _FedoraTopPanel extends StatelessWidget {
  const _FedoraTopPanel({
    required this.activeVariantLabel,
    required this.stepBadge,
    required this.themeMode,
    required this.isCompact,
  });

  final String activeVariantLabel;
  final String stepBadge;
  final AppThemeMode themeMode;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: const BoxDecoration(
        color: NeoColors.topPanelBg,
        border: Border(
          bottom: BorderSide(color: NeoColors.inkBlack, width: 2.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: themeMode.accentColor,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.workspaces_filled,
                  size: 13,
                  color: NeoColors.inkBlack,
                ),
                const SizedBox(width: 5),
                Text(
                  'Activities',
                  style: monoStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w900,
                    color: NeoColors.inkBlack,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (!isCompact)
            Text(
              'fedora-workstation :: os-memory-lab',
              style: monoStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: NeoColors.pureWhite.withValues(alpha: 0.78),
              ),
            ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 2),
            decoration: BoxDecoration(
              color: themeMode.accentSoftColor,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: NeoColors.inkBlack, width: 1.5),
            ),
            child: Text(
              activeVariantLabel,
              style: monoStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: NeoColors.inkBlack,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            stepBadge,
            style: monoStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: NeoColors.pureWhite,
            ),
          ),
        ],
      ),
    );
  }
}

class _WindowTitleBar extends StatelessWidget {
  const _WindowTitleBar({
    required this.activeSection,
    required this.onSectionSelected,
    required this.themeMode,
    required this.onThemeModeChanged,
    required this.isCompact,
  });

  final AppSection activeSection;
  final ValueChanged<AppSection> onSectionSelected;
  final AppThemeMode themeMode;
  final ValueChanged<AppThemeMode> onThemeModeChanged;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final navSwitcher = Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: NeoColors.cardWell,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: NeoColors.inkBlack, width: 2.2),
      ),
      child: Row(
        mainAxisSize: isCompact ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: isCompact
            ? MainAxisAlignment.spaceEvenly
            : MainAxisAlignment.start,
        children: [
          _NavTabChip(
            label: 'Simulate',
            icon: Icons.play_circle_fill_rounded,
            selected: activeSection == AppSection.simulate,
            accentColor: themeMode.accentColor,
            compact: isCompact,
            onTap: () => onSectionSelected(AppSection.simulate),
          ),
          const SizedBox(width: 3),
          _NavTabChip(
            label: 'Analysis',
            icon: Icons.analytics_rounded,
            selected: activeSection == AppSection.analysis,
            accentColor: themeMode.accentColor,
            compact: isCompact,
            onTap: () => onSectionSelected(AppSection.analysis),
          ),
          const SizedBox(width: 3),
          _NavTabChip(
            label: 'About',
            icon: Icons.info_rounded,
            selected: activeSection == AppSection.about,
            accentColor: themeMode.accentColor,
            compact: isCompact,
            onTap: () => onSectionSelected(AppSection.about),
          ),
        ],
      ),
    );

    final swatchBar = _ThemeSwatchBar(
      activeMode: themeMode,
      onSelect: onThemeModeChanged,
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isCompact ? 10 : 16,
        vertical: 10,
      ),
      decoration: const BoxDecoration(
        color: NeoColors.cardSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
        border: Border(
          bottom: BorderSide(color: NeoColors.inkBlack, width: 2.5),
        ),
      ),
      child: isCompact
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: themeMode.accentColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: NeoColors.inkBlack,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.memory_rounded,
                        size: 15,
                        color: NeoColors.inkBlack,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'LFU PAGE STUDIO',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    swatchBar,
                  ],
                ),
                const SizedBox(height: 8),
                navSwitcher,
              ],
            )
          : Row(
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: themeMode.accentColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: NeoColors.inkBlack,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.memory_rounded,
                        size: 16,
                        color: NeoColors.inkBlack,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'LFU PAGE STUDIO',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.4,
                          ),
                        ),
                        Text(
                          'OS Virtual Memory & Cache Eviction Lab',
                          style: monoStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: NeoColors.inkMuted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const Spacer(),
                navSwitcher,
                const SizedBox(width: 14),
                swatchBar,
              ],
            ),
    );
  }
}

class _ThemeSwatchBar extends StatelessWidget {
  const _ThemeSwatchBar({
    required this.activeMode,
    required this.onSelect,
  });

  final AppThemeMode activeMode;
  final ValueChanged<AppThemeMode> onSelect;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: AppThemeMode.values.map((mode) {
        final isSelected = mode == activeMode;
        return Padding(
          padding: const EdgeInsets.only(left: 7),
          child: Tooltip(
            message: mode.tooltip,
            child: InkWell(
              onTap: () => onSelect(mode),
              customBorder: const CircleBorder(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                width: 30,
                height: 30,
                transform: isSelected
                    ? Matrix4.translationValues(1, 1, 0)
                    : Matrix4.identity(),
                decoration: BoxDecoration(
                  color: mode.swatchColor,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: NeoColors.inkBlack,
                    width: 2,
                  ),
                  boxShadow: isSelected
                      ? const [
                          BoxShadow(
                            color: NeoColors.inkBlack,
                            offset: Offset(1, 1),
                            blurRadius: 0,
                          ),
                        ]
                      : NeoColors.hardShadowSm,
                ),
                alignment: Alignment.center,
                child: isSelected
                    ? Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: NeoColors.inkBlack,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: NeoColors.pureWhite,
                            width: 1.5,
                          ),
                        ),
                      )
                    : null,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _NavTabChip extends StatelessWidget {
  const _NavTabChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accentColor,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accentColor;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 5 : 6,
        ),
        decoration: BoxDecoration(
          color: selected ? accentColor : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          border: selected
              ? Border.all(color: NeoColors.inkBlack, width: 2)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: compact ? 13 : 14,
              color: NeoColors.inkBlack,
            ),
            SizedBox(width: compact ? 4 : 5),
            Text(
              label,
              style: monoStyle(
                fontSize: compact ? 10.5 : 12,
                fontWeight: FontWeight.w800,
                color: NeoColors.inkBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DoodleBackdropPainter extends CustomPainter {
  const _DoodleBackdropPainter({required this.themeMode});

  final AppThemeMode themeMode;

  @override
  void paint(Canvas canvas, Size size) {
    final wavePaint = Paint()..color = themeMode.backdropWaveColor;
    final wavePath = Path()
      ..moveTo(size.width * 0.42, 0)
      ..quadraticBezierTo(
        size.width * 0.62,
        size.height * 0.45,
        size.width * 0.35,
        size.height,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(wavePath, wavePaint);

    final ink = Paint()
      ..color = NeoColors.inkBlack
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    _drawAsterisk(canvas, const Offset(44, 62), 14, ink);
    _drawSparkle(canvas, Offset(52, size.height - 74), 16, ink);

    final topRightLoop = Path()
      ..moveTo(size.width - 78, 44)
      ..cubicTo(
        size.width - 44,
        24,
        size.width - 28,
        74,
        size.width - 62,
        78,
      )
      ..cubicTo(
        size.width - 84,
        80,
        size.width - 64,
        42,
        size.width - 24,
        58,
      );
    canvas.drawPath(topRightLoop, ink);

    _drawSparkle(canvas, Offset(size.width - 56, size.height - 68), 14, ink);
    _drawAsterisk(canvas, Offset(size.width - 96, size.height - 44), 9, ink);
  }

  void _drawAsterisk(Canvas canvas, Offset c, double r, Paint paint) {
    const angles = [0.0, 0.785398, 1.570796, 2.356194];
    for (var i = 0; i < angles.length; i++) {
      final len = r * (i.isEven ? 1.0 : 0.75);
      final dx = len * _cos(angles[i]);
      final dy = len * _sin(angles[i]);
      canvas.drawLine(
        Offset(c.dx - dx, c.dy - dy),
        Offset(c.dx + dx, c.dy + dy),
        paint,
      );
    }
  }

  void _drawSparkle(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  double _cos(double rad) {
    if ((rad - 0.0).abs() < 0.01) return 1.0;
    if ((rad - 0.785398).abs() < 0.01) return 0.7071;
    if ((rad - 1.570796).abs() < 0.01) return 0.0;
    return -0.7071;
  }

  double _sin(double rad) {
    if ((rad - 0.0).abs() < 0.01) return 0.0;
    if ((rad - 0.785398).abs() < 0.01) return 0.7071;
    if ((rad - 1.570796).abs() < 0.01) return 1.0;
    return 0.7071;
  }

  @override
  bool shouldRepaint(covariant _DoodleBackdropPainter oldDelegate) =>
      oldDelegate.themeMode != themeMode;
}