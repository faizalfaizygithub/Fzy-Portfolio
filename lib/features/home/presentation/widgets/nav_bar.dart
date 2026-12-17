import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_dimens.dart';
import '../../../../core/constants/app_info.dart';
import '../../../../core/constants/app_sections.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/link_launcher.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/editorial.dart';
import '../../../../shared/animations/hover_builder.dart';
import '../../../../shared/animations/magnetic.dart';
import '../../../../shared/animations/roll_text.dart';
import '../providers/navigation_provider.dart';

/// Fixed header, after the reference: brand glyph + first name on the
/// left, a few quiet links, and a white "View My Work" pill on the right.
/// Transparent over the hero; a blurred charcoal bar once scrolled. Slides
/// away while scrolling down.
class NavBar extends StatelessWidget {
  const NavBar({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();
    final g = gutter(context);
    final desktop = context.isDesktop;
    final solid = nav.isScrolled && !nav.menuOpen;

    final links = <(String, VoidCallback, AppSection?)>[
      ('Work', () => nav.scrollTo(AppSection.projects), AppSection.projects),
      (
        'Services',
        () => nav.scrollTo(AppSection.expertise),
        AppSection.expertise,
      ),
      ('Resume', LinkLauncher.downloadResume, null),
      ('Contact', () => nav.scrollTo(AppSection.contact), AppSection.contact),
    ];

    final bar = AnimatedContainer(
      duration: AppDurations.medium,
      curve: AppCurves.out,
      height: desktop ? (solid ? 76 : 104) : 68,
      padding: EdgeInsets.symmetric(horizontal: g),
      decoration: BoxDecoration(
        color: solid
            ? AppColors.background.withValues(alpha: 0.74)
            : Colors.transparent,
        border: Border(
          bottom: BorderSide(
            color: solid ? AppColors.border : Colors.transparent,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: _Brand(onTap: () => nav.scrollTo(AppSection.home)),
            ),
          ),
          if (desktop) ...[
            for (final (label, onTap, section) in links)
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: fluid(context, 14, 30),
                ),
                child: _NavLink(
                  label: label,
                  active: section != null && nav.activeSection == section,
                  onTap: onTap,
                ),
              ),
            SizedBox(width: fluid(context, 24, 88)),
            Magnetic(
              strength: 0.2,
              child: _NavCta(onTap: () => nav.scrollTo(AppSection.projects)),
            ),
          ] else
            _MenuButton(
              open: nav.menuOpen,
              onTap: () => nav.setMenuOpen(!nav.menuOpen),
            ),
        ],
      ),
    );

    final blurred = solid
        ? ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: bar,
            ),
          )
        : bar;

    return AnimatedSlide(
      duration: AppDurations.medium,
      curve: AppCurves.out,
      offset: nav.navHidden ? const Offset(0, -1.2) : Offset.zero,
      child: blurred,
    );
  }
}

/// Accent calligraphic "f" followed by the first name.
class _Brand extends StatelessWidget {
  const _Brand({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HoverBuilder(
      onTap: onTap,
      semanticLabel: '${AppInfo.name} — back to top',
      builder: (context, hovered) => Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          AnimatedRotation(
            duration: AppDurations.slow,
            curve: AppCurves.spring,
            turns: hovered ? -0.04 : 0,
            child: Transform.translate(
              offset: const Offset(0, -2),
              child: Text(
                'f',
                style: AppTypography.serif(
                  const TextStyle(
                    fontSize: 38,
                    height: 1,
                    fontStyle: FontStyle.italic,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: RollText(
              AppInfo.firstName,
              active: hovered,
              style: AppTypography.label(
                const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.6,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  const _NavLink({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HoverBuilder(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, hovered) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RollText(
            label,
            active: hovered,
            style: AppTypography.label(
              TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w400,
                letterSpacing: -0.2,
                color: hovered || active
                    ? AppColors.paper
                    : AppColors.textPrimary.withValues(alpha: 0.86),
              ),
            ),
          ),
          const SizedBox(height: 6),
          // Accent dot marks the section in view.
          AnimatedScale(
            duration: AppDurations.medium,
            curve: AppCurves.spring,
            scale: active ? 1 : 0,
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NavCta extends StatelessWidget {
  const _NavCta({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HoverBuilder(
      onTap: onTap,
      semanticLabel: 'View my work',
      builder: (context, hovered) =>
          PillButtonFace(label: 'View My Work', active: hovered),
    );
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.open, required this.onTap});

  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HoverBuilder(
      onTap: onTap,
      semanticLabel: open ? 'Close menu' : 'Open menu',
      builder: (context, hovered) => Container(
        height: 46,
        padding: const EdgeInsets.fromLTRB(5, 5, 18, 5),
        decoration: const BoxDecoration(
          color: AppColors.paper,
          borderRadius: AppRadius.button,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.accent,
              ),
              child: AnimatedRotation(
                duration: AppDurations.medium,
                curve: AppCurves.spring,
                turns: open ? 0.125 : 0,
                child: const Icon(
                  Icons.add_rounded,
                  size: 20,
                  color: AppColors.onAccent,
                ),
              ),
            ),
            const SizedBox(width: 10),
            AnimatedSwitcher(
              duration: AppDurations.fast,
              child: Text(
                open ? 'Close' : 'Menu',
                key: ValueKey(open),
                style: AppTypography.label(
                  const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textInverse,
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

/// Full-screen menu: numbered links that rise in one by one, then contact
/// details. Drops in like a curtain from the top.
class MenuOverlay extends StatelessWidget {
  const MenuOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final nav = context.watch<NavigationProvider>();
    final open = nav.menuOpen;
    final g = gutter(context);
    final items = AppSection.navItems;

    void go(AppSection s) {
      nav.setMenuOpen(false);
      Future<void>.delayed(
        const Duration(milliseconds: 380),
        () => nav.scrollTo(s),
      );
    }

    return IgnorePointer(
      ignoring: !open,
      child: TweenAnimationBuilder<double>(
        tween: Tween(end: open ? 1 : 0),
        duration: const Duration(milliseconds: 800),
        curve: AppCurves.inOut,
        builder: (context, t, child) => ClipRect(
          clipper: _CurtainClipper(t),
          child: t == 0 ? const SizedBox.shrink() : child,
        ),
        child: Material(
          color: AppColors.background,
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.fromLTRB(g, 88, g, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          for (var i = 0; i < items.length; i++)
                            _MenuItem(
                              index: i,
                              open: open,
                              section: items[i],
                              active: nav.activeSection == items[i],
                              onTap: () => go(items[i]),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _Stagger(
                    open: open,
                    index: items.length + 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        HoverBuilder(
                          onTap: LinkLauncher.email,
                          semanticLabel: 'Email ${AppInfo.email}',
                          builder: (context, h) => Text(
                            AppInfo.email,
                            style: AppTypography.heading(
                              const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.w600,
                                letterSpacing: -0.3,
                                color: AppColors.textPrimary,
                                decoration: TextDecoration.underline,
                                decorationColor: AppColors.accent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 20,
                          runSpacing: 8,
                          children: [
                            _SmallLink('LinkedIn', LinkLauncher.linkedIn),
                            if (AppInfo.hasGitHub)
                              _SmallLink('GitHub', LinkLauncher.gitHub),
                            _SmallLink('Phone', LinkLauncher.phone),
                            _SmallLink('Resume', LinkLauncher.downloadResume),
                          ],
                        ),
                        const SizedBox(height: 20),
                        AppButton(
                          label: 'Start a project',
                          icon: Icons.north_east_rounded,
                          onPressed: () => go(AppSection.contact),
                        ),
                      ],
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

class _CurtainClipper extends CustomClipper<Rect> {
  _CurtainClipper(this.t);

  final double t;

  @override
  Rect getClip(Size size) => Rect.fromLTWH(0, 0, size.width, size.height * t);

  @override
  bool shouldReclip(_CurtainClipper old) => old.t != t;
}

class _Stagger extends StatelessWidget {
  const _Stagger({
    required this.open,
    required this.index,
    required this.child,
  });

  final bool open;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedSlide(
      duration: Duration(milliseconds: 700 + index * 60),
      curve: AppCurves.power4Out,
      offset: open ? Offset.zero : const Offset(0, 0.6),
      child: AnimatedOpacity(
        duration: Duration(milliseconds: 500 + index * 60),
        opacity: open ? 1 : 0,
        child: child,
      ),
    );
  }
}

class _MenuItem extends StatelessWidget {
  const _MenuItem({
    required this.index,
    required this.open,
    required this.section,
    required this.active,
    required this.onTap,
  });

  final int index;
  final bool open;
  final AppSection section;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return _Stagger(
      open: open,
      index: index,
      child: HoverBuilder(
        onTap: onTap,
        semanticLabel: section.label,
        builder: (context, hovered) => Container(
          decoration: BoxDecoration(
            border: index == 0
                ? null
                : const Border(top: BorderSide(color: AppColors.borderStrong)),
          ),
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              SizedBox(
                width: 36,
                child: Text(
                  (index + 1).toString().padLeft(2, '0'),
                  style: AppTypography.eyebrow(
                    color: active ? AppColors.accent : AppColors.textMuted,
                  ),
                ),
              ),
              Expanded(
                child: AnimatedPadding(
                  duration: AppDurations.medium,
                  curve: AppCurves.out,
                  padding: EdgeInsets.only(left: hovered ? 12 : 0),
                  child: Text(
                    section.label,
                    style: AppTypography.heading(
                      TextStyle(
                        fontSize: fluid(context, 40, 64),
                        height: 1.08,
                        fontWeight: FontWeight.w500,
                        letterSpacing: -1.8,
                        color: hovered || active
                            ? AppColors.textPrimary
                            : AppColors.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              AnimatedRotation(
                duration: AppDurations.medium,
                turns: hovered ? 0.125 : 0,
                child: Icon(
                  Icons.north_east_rounded,
                  color: hovered || active
                      ? AppColors.accent
                      : AppColors.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SmallLink extends StatelessWidget {
  const _SmallLink(this.label, this.onTap);

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return HoverBuilder(
      onTap: onTap,
      semanticLabel: label,
      builder: (context, h) => Text(
        label,
        style: AppTypography.label(
          TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: h ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
      ),
    );
  }
}
