import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum StoryButtonVariant {
  accent,
  jungle,
  ocean,
  coral,
  secondary,
  danger,
}

class StoryActionButton extends StatefulWidget {
  const StoryActionButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leading,
    this.variant = StoryButtonVariant.secondary,
    this.fullWidth = false,
    this.semanticLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Widget? leading;
  final StoryButtonVariant variant;
  final bool fullWidth;
  final String? semanticLabel;

  @override
  State<StoryActionButton> createState() => _StoryActionButtonState();
}

class _StoryActionButtonState extends State<StoryActionButton> {
  bool _pressed = false;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final enabled = widget.onPressed != null;

    Color bg;
    Color shadow;
    Color fg;

    switch (widget.variant) {
      case StoryButtonVariant.accent:
        bg = palette.mangoAccent;
        shadow = palette.mangoShadow;
        fg = palette.onMangoAccent;
      case StoryButtonVariant.jungle:
        bg = palette.junglePrimary;
        shadow = palette.jungleShadow;
        fg = palette.onJunglePrimary;
      case StoryButtonVariant.ocean:
        bg = palette.oceanBlue;
        shadow = palette.oceanShadow;
        fg = Colors.white;
      case StoryButtonVariant.coral:
        bg = palette.coralRed;
        shadow = palette.coralShadow;
        fg = Colors.white;
      case StoryButtonVariant.secondary:
        bg = palette.elevatedSurface;
        shadow = palette.controlBorder;
        fg = palette.inkPrimary;
      case StoryButtonVariant.danger:
        bg = isDark ? const Color(0xFFFF8F8F) : const Color(0xFFE03E3E);
        shadow = isDark ? const Color(0xFFC44646) : const Color(0xFFA82424);
        fg = isDark ? const Color(0xFF300808) : Colors.white;
    }

    if (!enabled) {
      bg = palette.warmSurface;
      shadow = palette.controlBorder;
      fg = palette.inkSecondary;
    }

    final pressOffset = (_pressed && enabled) ? 3.5 : 0.0;
    final bottomLip = (_pressed && enabled) ? 1.5 : 5.0;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.semanticLabel ?? widget.label,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor:
            enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        onShowHoverHighlight: (v) => setState(() => _hovered = v),
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            width: widget.fullWidth ? double.infinity : null,
            constraints: const BoxConstraints(minHeight: 54, minWidth: 54),
            margin: EdgeInsets.only(top: pressOffset),
            padding: widget.leading == null
                ? const EdgeInsets.symmetric(horizontal: 22, vertical: 14)
                : const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              color: _hovered && enabled
                  ? Color.alphaBlend(Colors.white.withValues(alpha: 0.10), bg)
                  : bg,
              borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
              border: Border.all(
                color: shadow.withValues(alpha: 0.65),
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: shadow,
                  offset: Offset(0, bottomLip),
                  blurRadius: 0,
                ),
              ],
            ),
            child: ExcludeSemantics(
              child: Row(
                mainAxisSize:
                    widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.leading != null || widget.icon != null) ...[
                    widget.leading ?? Icon(widget.icon, size: 22, color: fg),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      widget.label,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: fg,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PhonicsTileButton extends StatefulWidget {
  const PhonicsTileButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.sublabel,
    this.isSelected = false,
    this.isCorrect = false,
    this.minWidth = 96,
    this.semanticLabel,
  });

  final String text;
  final String? sublabel;
  final VoidCallback? onPressed;
  final bool isSelected;
  final bool isCorrect;
  final double minWidth;
  final String? semanticLabel;

  @override
  State<PhonicsTileButton> createState() => _PhonicsTileButtonState();
}

class _PhonicsTileButtonState extends State<PhonicsTileButton> {
  bool _pressed = false;

  static const _vowels = {'a', 'i', 'u', 'e', 'o'};

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = widget.onPressed != null;
    final lower = widget.text.trim().toLowerCase();

    Color bg;
    Color lip;
    Color fg;

    if (widget.isCorrect) {
      bg = palette.junglePrimary;
      lip = palette.jungleShadow;
      fg = palette.onJunglePrimary;
    } else if (widget.isSelected) {
      bg = palette.mangoAccent;
      lip = palette.mangoShadow;
      fg = palette.onMangoAccent;
    } else if (lower.length == 1 && _vowels.contains(lower)) {
      bg = palette.coralRed;
      lip = palette.coralShadow;
      fg = Colors.white;
    } else if (lower.length == 1) {
      bg = palette.oceanBlue;
      lip = palette.oceanShadow;
      fg = Colors.white;
    } else {
      bg = palette.elevatedSurface;
      lip = palette.controlBorder;
      fg = palette.inkPrimary;
    }

    final pressOffset = (_pressed && enabled) ? 4.0 : 0.0;
    final bottomLip = (_pressed && enabled) ? 1.5 : 6.0;

    return Semantics(
      button: true,
      enabled: enabled,
      selected: widget.isSelected || widget.isCorrect,
      label: widget.semanticLabel ?? 'Keping baca ${widget.text}',
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor:
            enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) {
              widget.onPressed?.call();
              return null;
            },
          ),
        },
        child: GestureDetector(
          onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
          onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
          onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
          onTap: widget.onPressed,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            constraints: BoxConstraints(
              minWidth: widget.minWidth,
              minHeight: 78,
            ),
            margin: EdgeInsets.only(top: pressOffset),
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: lip.withValues(alpha: 0.7),
                width: 2.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: lip,
                  offset: Offset(0, bottomLip),
                  blurRadius: 0,
                ),
              ],
            ),
            child: ExcludeSemantics(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.text,
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: fg,
                          letterSpacing: 0.5,
                        ),
                      ),
                      if (widget.isCorrect) ...[
                        const SizedBox(width: 6),
                        Icon(Icons.star_rounded, size: 24, color: fg),
                      ],
                    ],
                  ),
                  if (widget.sublabel != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      widget.sublabel!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: fg.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StatusTag extends StatelessWidget {
  const StatusTag({
    super.key,
    required this.label,
    this.icon,
    this.emphasized = false,
  });

  final String label;
  final IconData? icon;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bg = emphasized ? palette.junglePrimary : palette.warmSurface;
    final fg = emphasized ? palette.onJunglePrimary : palette.inkPrimary;
    final border = emphasized ? palette.jungleShadow : palette.controlBorder;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTheme.chipRadius),
        border: Border.all(color: border, width: 1.6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            ExcludeSemantics(child: Icon(icon, size: 16, color: fg)),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: fg,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class StarProgressBar extends StatelessWidget {
  const StarProgressBar({
    super.key,
    required this.currentStep,
    required this.totalSteps,
  });

  final int currentStep;
  final int totalSteps;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: [
        for (var i = 0; i < totalSteps; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: i == currentStep ? 30 : 22,
            height: 22,
            decoration: BoxDecoration(
              color: i <= currentStep
                  ? palette.mangoAccent
                  : palette.warmSurface,
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: i <= currentStep
                    ? palette.mangoShadow
                    : palette.controlBorder,
                width: 2,
              ),
            ),
            child: i < currentStep
                ? Icon(
                    Icons.star_rounded,
                    size: 14,
                    color: palette.onMangoAccent,
                  )
                : null,
          ),
      ],
    );
  }
}
