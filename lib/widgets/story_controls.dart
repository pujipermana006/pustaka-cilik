import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum StoryButtonVariant { accent, jungle, ocean, coral, secondary, danger }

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
  bool _focused = false;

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
        fg = isDark ? palette.paperBackground : Colors.white;
      case StoryButtonVariant.coral:
        bg = palette.coralRed;
        shadow = palette.coralShadow;
        fg = isDark ? palette.paperBackground : Colors.white;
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
    final bottomLip = (_pressed && enabled) ? 0.5 : 3.5;

    return Semantics(
      button: true,
      enabled: enabled,
      onTap: widget.onPressed,
      label: widget.semanticLabel ?? widget.label,
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
        onShowFocusHighlight: (v) => setState(() => _focused = v),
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
            duration: context.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 90),
            width: widget.fullWidth ? double.infinity : null,
            constraints: const BoxConstraints(minHeight: 54, minWidth: 54),
            transform: Matrix4.translationValues(
              0,
              context.reduceMotion ? 0 : pressOffset,
              0,
            ),
            padding: widget.leading == null
                ? const EdgeInsets.symmetric(horizontal: 18, vertical: 12)
                : const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              color: _hovered && enabled
                  ? Color.alphaBlend(Colors.white.withValues(alpha: 0.10), bg)
                  : bg,
              borderRadius: BorderRadius.circular(AppTheme.buttonRadius),
              border: Border.all(
                color: _focused
                    ? palette.focusRing
                    : shadow.withValues(alpha: 0.48),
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
                mainAxisSize: widget.fullWidth
                    ? MainAxisSize.max
                    : MainAxisSize.min,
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

/// Keep mode choices visible together above the activity on narrow screens.
class StoryModes extends StatelessWidget {
  const StoryModes({super.key, required this.children});
  final List<StoryActionButton> children;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return LayoutBuilder(
      builder: (context, box) {
        if (box.maxWidth >= 700) {
          return Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: children,
          );
        }
        final columns =
            children.length == 4 ||
                MediaQuery.textScalerOf(context).scale(14) > 18
            ? 2
            : children.length;
        final width = (box.maxWidth - (columns - 1) * 8) / columns;
        return Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            for (final choice in children)
              SizedBox(width: width, child: _choice(context, choice, palette)),
          ],
        );
      },
    );
  }

  Widget _choice(
    BuildContext context,
    StoryActionButton choice,
    AppPalette palette,
  ) {
    final selected = choice.variant != StoryButtonVariant.secondary;
    return Semantics(
      selected: selected,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: selected
              ? palette.junglePrimary
              : palette.elevatedSurface,
          foregroundColor: selected
              ? palette.onJunglePrimary
              : palette.inkPrimary,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: selected ? palette.jungleShadow : palette.controlBorder,
              width: 1.6,
            ),
          ),
          elevation: selected ? 2 : 0,
        ),
        onPressed: choice.onPressed,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? palette.mangoAccent : palette.warmSurface,
              ),
              child: Icon(
                choice.icon,
                size: 22,
                color: selected ? palette.onMangoAccent : palette.junglePrimary,
              ),
            ),
            const SizedBox(height: 3),
            ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: MediaQuery.textScalerOf(context).scale(32),
              ),
              child: Center(
                child: Text(
                  choice.label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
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
    this.isHint = false,
    this.minWidth = 96,
    this.semanticLabel,
  });

  final String text;
  final String? sublabel;
  final VoidCallback? onPressed;
  final bool isSelected;
  final bool isCorrect;
  final bool isHint;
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lower = widget.text.trim().toLowerCase();

    Color bg;
    Color lip;
    Color fg;

    if (widget.isCorrect) {
      bg = palette.junglePrimary;
      lip = palette.jungleShadow;
      fg = palette.onJunglePrimary;
    } else if (widget.isHint) {
      bg = palette.mangoAccent;
      lip = palette.mangoShadow;
      fg = palette.onMangoAccent;
    } else if (lower.length == 1 && _vowels.contains(lower)) {
      bg = palette.coralRed;
      lip = palette.coralShadow;
      fg = isDark ? palette.paperBackground : Colors.white;
    } else if (lower.length == 1) {
      bg = palette.oceanBlue;
      lip = palette.oceanShadow;
      fg = isDark ? palette.paperBackground : Colors.white;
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
      hint: widget.isHint ? 'Ketuk keping ini' : null,
      label: widget.semanticLabel ?? 'Keping baca ${widget.text}',
      child: FocusableActionDetector(
        enabled: enabled,
        mouseCursor: enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.forbidden,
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
            duration: context.reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 90),
            constraints: BoxConstraints(
              minWidth: widget.minWidth,
              minHeight: 78,
            ),
            transform: Matrix4.translationValues(
              0,
              context.reduceMotion ? 0 : pressOffset,
              0,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: widget.isSelected && !widget.isCorrect
                  ? Color.alphaBlend(fg.withValues(alpha: .18), bg)
                  : bg,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: lip.withValues(alpha: 0.7), width: 2.2),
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
                      if (widget.isHint)
                        Icon(Icons.touch_app_rounded, size: 22, color: fg),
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
