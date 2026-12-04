import 'package:flutter/material.dart';
import '../theme/neo_brutalist_theme.dart';

class NeoCard extends StatelessWidget {
  const NeoCard({
    super.key,
    required this.child,
    this.color = NeoColors.cardSurface,
    this.padding = const EdgeInsets.all(16),
    this.borderWidth = 2.5,
    this.shadow = NeoColors.hardShadowMd,
    this.borderRadius = 14,
  });

  final Widget child;
  final Color color;
  final EdgeInsetsGeometry padding;
  final double borderWidth;
  final List<BoxShadow> shadow;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: NeoColors.inkBlack, width: borderWidth),
        boxShadow: shadow,
      ),
      child: child,
    );
  }
}

class NeoPillButton extends StatelessWidget {
  const NeoPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor = NeoColors.cardSurface,
    this.foregroundColor = NeoColors.inkBlack,
    this.isActive = false,
    this.compact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;
  final bool isActive;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final bg = isActive ? NeoColors.electricLime : backgroundColor;
    final fg = isActive ? NeoColors.inkBlack : foregroundColor;

    return Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 11 : 14,
            vertical: compact ? 7 : 10,
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: NeoColors.inkBlack, width: 2.2),
            boxShadow: enabled ? NeoColors.hardShadowSm : const [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: compact ? 14 : 16, color: fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: monoStyle(
                  fontSize: compact ? 11 : 12,
                  fontWeight: FontWeight.w900,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Signature lime highlighter stroke under key titles (matches target style)
class NeoHighlightedTitle extends StatelessWidget {
  const NeoHighlightedTitle({
    super.key,
    required this.text,
    this.fontSize = 13,
  });

  final String text;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 0,
          right: 0,
          bottom: 1,
          child: Container(
            height: 7,
            decoration: BoxDecoration(
              color: NeoColors.electricLime,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ),
        Text(
          text,
          style: monoStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
            color: NeoColors.inkBlack,
          ),
        ),
      ],
    );
  }
}