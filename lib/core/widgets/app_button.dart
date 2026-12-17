import 'package:flutter/material.dart';

import '../../shared/animations/hover_builder.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimens.dart';
import '../theme/app_typography.dart';

enum AppButtonVariant { primary, outline, ghost }

/// Pill button: an icon in a circle on the left, then the label.
///
/// On hover the circle floods the whole pill (accent on the primary
/// variant, white on the others), the label flips to the contrasting ink
/// and the arrow nudges forward.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.variant = AppButtonVariant.primary,
    this.compact = false,
    this.expand = false,
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final AppButtonVariant variant;
  final bool compact;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;

    return HoverBuilder(
      onTap: enabled ? onPressed : null,
      semanticLabel: label,
      builder: (context, hovered) => AnimatedOpacity(
        duration: AppDurations.fast,
        opacity: enabled || loading ? 1 : 0.5,
        child: PillButtonFace(
          label: label,
          icon: icon ?? Icons.arrow_forward_rounded,
          active: hovered && enabled,
          variant: variant,
          compact: compact,
          expand: expand,
          loading: loading,
        ),
      ),
    );
  }
}

/// The visual of [AppButton], reusable where hover is driven elsewhere
/// (e.g. the nav CTA, which adds a magnetic pull).
class PillButtonFace extends StatelessWidget {
  const PillButtonFace({
    super.key,
    required this.label,
    required this.active,
    this.icon = Icons.arrow_forward_rounded,
    this.variant = AppButtonVariant.primary,
    this.compact = false,
    this.expand = false,
    this.loading = false,
  });

  final String label;
  final IconData icon;
  final bool active;
  final AppButtonVariant variant;
  final bool compact;
  final bool expand;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final height = compact ? 46.0 : 56.0;
    const inset = 5.0;
    final circle = height - inset * 2;
    final isPrimary = variant == AppButtonVariant.primary;

    // Resting and flooded colors per variant.
    final base = isPrimary ? AppColors.paper : Colors.transparent;
    final flood = isPrimary ? AppColors.accent : AppColors.paper;
    final circleColor = isPrimary ? AppColors.accent : AppColors.paper;
    final iconColor = isPrimary ? AppColors.onAccent : AppColors.textInverse;
    final restInk = isPrimary ? AppColors.textInverse : AppColors.textPrimary;
    final activeInk = isPrimary ? AppColors.onAccent : AppColors.textInverse;

    final labelStyle = AppTypography.label(
      TextStyle(
        fontSize: compact ? 15 : 16.5,
        fontWeight: FontWeight.w500,
        letterSpacing: -0.2,
        color: active ? activeInk : restInk,
      ),
    );

    final iconWidget = loading
        ? SizedBox.square(
            dimension: circle * 0.4,
            child: CircularProgressIndicator(strokeWidth: 2, color: iconColor),
          )
        : AnimatedSlide(
            duration: AppDurations.medium,
            curve: AppCurves.out,
            offset: active ? const Offset(0.18, 0) : Offset.zero,
            child: Icon(icon, size: compact ? 18 : 20, color: iconColor),
          );

    return AnimatedScale(
      duration: AppDurations.medium,
      curve: AppCurves.out,
      scale: active ? 1.02 : 1,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: base,
          borderRadius: AppRadius.button,
          border: variant == AppButtonVariant.outline
              ? Border.all(color: AppColors.borderStrong)
              : null,
        ),
        child: Stack(
          alignment: AlignmentDirectional.centerStart,
          children: [
            // The flood: starts as the icon circle, grows to fill the pill.
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.all(inset),
                child: LayoutBuilder(
                  builder: (context, c) => Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 520),
                      curve: AppCurves.expoOut,
                      width: active ? c.maxWidth : circle,
                      height: circle,
                      decoration: BoxDecoration(
                        color: active ? flood : circleColor,
                        borderRadius: AppRadius.button,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                left: inset,
                right: compact ? 20 : 26,
              ),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                children: [
                  SizedBox(
                    width: circle,
                    height: circle,
                    child: Center(child: iconWidget),
                  ),
                  SizedBox(width: compact ? 12 : 16),
                  if (expand)
                    Expanded(
                      child: Text(
                        label,
                        style: labelStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    )
                  else
                    Flexible(
                      child: Text(
                        label,
                        style: labelStyle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
