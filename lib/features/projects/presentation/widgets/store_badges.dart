import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/utils/link_launcher.dart';
import '../../../../shared/animations/hover_builder.dart';
import '../../domain/project.dart';

/// "Get it on Google Play" / "Download on the App Store" buttons for a
/// project's store listings. Renders nothing when the project has none.
class StoreBadges extends StatelessWidget {
  const StoreBadges({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        if (project.hasPlayStore)
          _StoreBadge(
            icon: FontAwesomeIcons.googlePlay.data,
            caption: 'GET IT ON',
            store: 'Google Play',
            accent: project.accent,
            url: project.playStoreUrl!,
          ),
        if (project.hasAppStore)
          _StoreBadge(
            icon: FontAwesomeIcons.apple.data,
            caption: 'Download on the',
            store: 'App Store',
            accent: project.accent,
            url: project.appStoreUrl!,
            iconSize: 28,
          ),
      ],
    );
  }
}

class _StoreBadge extends StatelessWidget {
  const _StoreBadge({
    required this.icon,
    required this.caption,
    required this.store,
    required this.accent,
    required this.url,
    this.iconSize = 24,
  });

  final IconData icon;
  final String caption;
  final String store;
  final Color accent;
  final String url;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return HoverBuilder(
      onTap: () => LinkLauncher.open(url),
      semanticLabel: '$caption $store',
      builder: (context, hovered) => AnimatedContainer(
        duration: AppDurations.fast,
        curve: AppCurves.smooth,
        height: 60,
        constraints: const BoxConstraints(minWidth: 190),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md + 2),
        transform: Matrix4.translationValues(0, hovered ? -3 : 0, 0),
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: hovered ? accent : AppColors.borderStrong,
            width: 1.2,
          ),
          boxShadow: [
            if (hovered)
              BoxShadow(
                color: accent.withValues(alpha: 0.22),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 30,
              child: Icon(icon, size: iconSize, color: AppColors.paper),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  caption,
                  style: theme.labelSmall?.copyWith(
                    color: AppColors.paper.withValues(alpha: 0.85),
                    fontSize: 10.5,
                    letterSpacing: 0.4,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  store,
                  style: theme.titleMedium?.copyWith(
                    color: AppColors.paper,
                    fontWeight: FontWeight.w600,
                    fontSize: 19,
                    height: 1.1,
                    letterSpacing: -0.2,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
