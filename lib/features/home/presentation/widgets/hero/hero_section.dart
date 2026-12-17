import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_dimens.dart';
import '../../../../../core/constants/app_info.dart';
import '../../../../../core/constants/app_sections.dart';
import '../../../../../core/responsive/responsive.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/widgets/editorial.dart';
import '../../../../../shared/animations/hover_builder.dart';
import '../../../../../shared/animations/scroll_select.dart';
import '../../providers/intro_controller.dart';
import '../../providers/navigation_provider.dart';

/// Full-height charcoal hero, after a studio portrait composition:
/// "Hi, I'm" over an oversized accent first name on the left, a black and
/// white cut-out portrait in the middle (colour blooms back in on hover),
/// a short intro on the right, and quiet copy in the bottom corners.
class HeroSection extends StatefulWidget {
  const HeroSection({super.key});

  @override
  State<HeroSection> createState() => _HeroSectionState();
}

class _HeroSectionState extends State<HeroSection> {
  /// Pointer position normalised to -1..1, for subtle parallax.
  final _pointer = ValueNotifier<Offset>(Offset.zero);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage(AppInfo.portraitCutout), context);
  }

  @override
  void dispose() {
    _pointer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= Breakpoints.desktop;
    final height = size.height.clamp(wide ? 640.0 : 600.0, 1400.0);
    final play = context.select<IntroController, bool>((c) => c.done);
    final motion = !context.reduceMotion;

    final layout = wide
        ? _HeroLayout.desktop(context, size.width, height)
        : _HeroLayout.compact(context, size.width, height);

    return MouseRegion(
      onHover: motion
          ? (e) => _pointer.value = Offset(
              (e.localPosition.dx / size.width) * 2 - 1,
              (e.localPosition.dy / height) * 2 - 1,
            )
          : null,
      onExit: (_) => _pointer.value = Offset.zero,
      child: SizedBox(
        height: height,
        child: ScrollSelect<double>(
          initial: 0,
          // How far the hero has scrolled away (0..1).
          select: (m) => quantize((-m.top / m.height).clamp(0.0, 1.0), 300),
          builder: (context, scrolled, _) {
            final s = motion ? scrolled : 0.0;
            return ClipRect(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _Stage(layout: layout),
                  // Portrait.
                  Positioned(
                    left: layout.portrait.left,
                    top: layout.portrait.top,
                    width: layout.portrait.width,
                    height: layout.portrait.height,
                    child: _Portrait(
                      play: play,
                      pointer: _pointer,
                      scrolled: s,
                    ),
                  ),
                  // "Hi, I'm" + name.
                  Positioned(
                    left: layout.side,
                    top: layout.greetingTop,
                    right: wide ? null : layout.side,
                    child: _Greeting(
                      play: play,
                      pointer: _pointer,
                      scrolled: s,
                      greetingSize: layout.greetingSize,
                      nameSize: layout.nameSize,
                    ),
                  ),
                  // Keeps the bottom corner copy readable over the
                  // portrait on narrow screens.
                  if (!wide)
                    const Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      height: 180,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Color(0x00141414), Color(0xE6141414)],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ...layout.corners(play),
                  // Darken as the hero scrolls away so the page below
                  // feels like it rises over it.
                  if (motion)
                    IgnorePointer(
                      child: ColoredBox(
                        color: AppColors.background.withValues(
                          alpha: (scrolled * 0.92).clamp(0.0, 0.92),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Every measurement of the composition, for one screen class.
class _HeroLayout {
  _HeroLayout({
    required this.wide,
    required this.width,
    required this.height,
    required this.side,
    required this.portrait,
    required this.greetingTop,
    required this.greetingSize,
    required this.nameSize,
    required this.floorTop,
    required this.introTop,
    required this.introSize,
    required this.cornerSize,
  });

  /// Desktop & laptop: name left, portrait centre, intro right.
  factory _HeroLayout.desktop(BuildContext context, double w, double h) {
    final g = gutter(context);
    final pH = (h * 0.8).clamp(0.0, w * 0.62);
    final pW = pH * AppInfo.portraitAspect;
    final cx = w * 0.555;
    final nameSize = (w * 0.15).clamp(0.0, h * 0.25);
    return _HeroLayout(
      wide: true,
      width: w,
      height: h,
      side: g,
      portrait: Rect.fromLTWH(cx - pW / 2, h - pH, pW, pH),
      greetingTop: h * 0.22,
      greetingSize: (w * 0.042).clamp(36.0, 76.0),
      nameSize: nameSize,
      floorTop: h * 0.875,
      introTop: h * 0.4,
      introSize: fluid(context, 16, 20),
      cornerSize: fluid(context, 15, 19.5),
    );
  }

  /// Phones & tablets: greeting and intro stacked at the top, portrait
  /// rising from the bottom edge.
  factory _HeroLayout.compact(BuildContext context, double w, double h) {
    final g = gutter(context);
    final greetingSize = (w * 0.085).clamp(28.0, 56.0);
    final nameSize = ((w - g * 2) / 2.7).clamp(0.0, h * 0.19);
    final greetingTop = (h * 0.13).clamp(84.0, 140.0);
    final introTop = greetingTop + greetingSize * 1.3 + nameSize * 1.06 + 8;
    final introSize = w < Breakpoints.tablet ? 15.5 : 18.0;
    // Status line + three lines of copy.
    final introBottom = introTop + introSize * 5.6;
    final pH = [
      h * 0.6,
      h - introBottom - 12,
      (w * 0.98) / AppInfo.portraitAspect,
    ].reduce((a, b) => a < b ? a : b).clamp(h * 0.4, h);
    final pW = pH * AppInfo.portraitAspect;
    final cx = w * (w < Breakpoints.tablet ? 0.6 : 0.62);
    return _HeroLayout(
      wide: false,
      width: w,
      height: h,
      side: g,
      portrait: Rect.fromLTWH(cx - pW / 2, h - pH, pW, pH),
      greetingTop: greetingTop,
      greetingSize: greetingSize,
      nameSize: nameSize,
      floorTop: h * 0.9,
      introTop: introTop,
      introSize: introSize,
      cornerSize: w < Breakpoints.tablet ? 14.5 : 17,
    );
  }

  final bool wide;
  final double width;
  final double height;
  final double side;
  final Rect portrait;
  final double greetingTop;
  final double greetingSize;
  final double nameSize;
  final double floorTop;
  final double introTop;
  final double introSize;
  final double cornerSize;

  /// Spotlight centre, in Alignment space, just behind the head.
  Alignment get spotlight => Alignment(
    (portrait.center.dx / width) * 2 - 1,
    ((portrait.top + portrait.height * 0.22) / height) * 2 - 1,
  );

  List<Widget> corners(bool play) {
    final intro = _Intro(size: introSize, alignEnd: wide);
    return [
      if (wide)
        Positioned(
          right: side,
          top: introTop,
          width: (width * 0.21).clamp(240.0, 340.0),
          child: _Delayed(play: play, delay: 700, child: intro),
        )
      else
        Positioned(
          left: side,
          top: introTop,
          width: (width * 0.62).clamp(200.0, 360.0),
          child: _Delayed(play: play, delay: 700, child: intro),
        ),
      Positioned(
        left: side,
        bottom: wide ? 40 : 28,
        child: _Delayed(
          play: play,
          delay: 850,
          child: _Experience(size: cornerSize),
        ),
      ),
      Positioned(
        right: side,
        bottom: wide ? 40 : 28,
        child: _Delayed(
          play: play,
          delay: 950,
          child: _ScrollCue(size: cornerSize),
        ),
      ),
    ];
  }
}

/// Charcoal studio backdrop: soft spotlight behind the head, darker edges,
/// and a deep "floor" band the portrait sits in front of.
class _Stage extends StatelessWidget {
  const _Stage({required this.layout});

  final _HeroLayout layout;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: layout.spotlight,
              radius: layout.wide ? 0.95 : 1.25,
              colors: const [
                Color(0xFF3C3C3C),
                AppColors.stage,
                Color(0xFF232323),
                AppColors.stageEdge,
              ],
              stops: const [0, 0.38, 0.72, 1],
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: layout.floorTop,
          bottom: 0,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF1E1E1E), Color(0xFF171717)],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait({
    required this.play,
    required this.pointer,
    required this.scrolled,
  });

  final bool play;
  final ValueNotifier<Offset> pointer;
  final double scrolled;

  /// Luminance grayscale with a touch of extra contrast.
  static const _mono = ColorFilter.matrix([
    0.2338, 0.7867, 0.0794, 0, -14, //
    0.2338, 0.7867, 0.0794, 0, -14, //
    0.2338, 0.7867, 0.0794, 0, -14, //
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      AppInfo.portraitCutout,
      fit: BoxFit.contain,
      alignment: Alignment.bottomCenter,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Portrait of ${AppInfo.name}',
    );

    final bloom = HoverBuilder(
      cursor: SystemMouseCursors.basic,
      builder: (context, hovered) => Stack(
        fit: StackFit.expand,
        children: [
          ColorFiltered(colorFilter: _mono, child: image),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 900),
            curve: AppCurves.out,
            opacity: hovered ? 1 : 0,
            child: image,
          ),
        ],
      ),
    );
    if (context.reduceMotion) return bloom;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: play ? 1 : 0),
      duration: const Duration(milliseconds: 1700),
      curve: AppCurves.expoOut,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: ValueListenableBuilder<Offset>(
          valueListenable: pointer,
          child: child,
          builder: (context, p, child) => TweenAnimationBuilder<Offset>(
            tween: Tween(end: p),
            duration: const Duration(milliseconds: 900),
            curve: AppCurves.out,
            child: child,
            builder: (context, sp, child) => Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.identity()
                ..translateByDouble(
                  sp.dx * -12,
                  // Rise in on load, sink slightly while scrolling away.
                  (1 - t) * 90 + scrolled * 160 + sp.dy * -4,
                  0,
                  1,
                )
                ..scaleByDouble(
                  1.06 - 0.06 * t + scrolled * 0.05,
                  1.06 - 0.06 * t + scrolled * 0.05,
                  1,
                  1,
                ),
              child: child,
            ),
          ),
        ),
      ),
      child: bloom,
    );
  }
}

/// "Hi, I'm" and the oversized accent first name.
class _Greeting extends StatelessWidget {
  const _Greeting({
    required this.play,
    required this.pointer,
    required this.scrolled,
    required this.greetingSize,
    required this.nameSize,
  });

  final bool play;
  final ValueNotifier<Offset> pointer;
  final double scrolled;
  final double greetingSize;
  final double nameSize;

  @override
  Widget build(BuildContext context) {
    final motion = !context.reduceMotion;
    final hiStyle = AppTypography.heading(
      TextStyle(
        fontSize: greetingSize,
        height: 1.1,
        fontWeight: FontWeight.w400,
        letterSpacing: -greetingSize * 0.03,
        color: AppColors.textPrimary,
      ),
    );
    final nameStyle = AppTypography.heading(
      TextStyle(
        fontSize: nameSize,
        height: 1.0,
        fontWeight: FontWeight.w500,
        letterSpacing: -nameSize * 0.035,
        color: AppColors.accent,
      ),
    );
    final letters = AppInfo.firstName.split('');

    Widget block = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: greetingSize * 0.05),
          child: _Delayed(
            play: play,
            delay: 0,
            child: Text('Hi, I’m', style: hiStyle),
          ),
        ),
        SizedBox(height: greetingSize * 0.12),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < letters.length; i++)
                _RisingLetter(
                  letter: letters[i],
                  style: nameStyle,
                  play: play || !motion,
                  delay: Duration(milliseconds: 120 + 55 * i),
                ),
            ],
          ),
        ),
      ],
    );

    if (motion) {
      block = ValueListenableBuilder<Offset>(
        valueListenable: pointer,
        child: block,
        builder: (context, p, child) => TweenAnimationBuilder<Offset>(
          tween: Tween(end: p),
          duration: const Duration(milliseconds: 1100),
          curve: AppCurves.out,
          child: child,
          builder: (context, sp, child) => Transform.translate(
            offset: Offset(
              sp.dx * 10 - scrolled * 180,
              sp.dy * 6 - scrolled * 60,
            ),
            child: child,
          ),
        ),
      );
    }

    return Semantics(
      header: true,
      label: 'Hi, I’m ${AppInfo.name}, ${AppInfo.role}',
      child: ExcludeSemantics(child: block),
    );
  }
}

class _RisingLetter extends StatelessWidget {
  const _RisingLetter({
    required this.letter,
    required this.style,
    required this.play,
    required this.delay,
  });

  final String letter;
  final TextStyle style;
  final bool play;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final text = Text(letter, style: style);
    if (context.reduceMotion) return text;
    return ClipRect(
      clipper: const _BottomEdgeClipper(),
      child: Padding(
        // Room for descenders and the letter's side bearings.
        padding: EdgeInsets.only(bottom: (style.fontSize ?? 100) * 0.04),
        child: _DelayedTween(
          play: play,
          delay: delay,
          duration: const Duration(milliseconds: 1200),
          curve: AppCurves.power4Out,
          builder: (t, child) => FractionalTranslation(
            translation: Offset(0, 1.05 * (1 - t)),
            child: Transform.rotate(
              angle: (1 - t) * 0.1,
              alignment: Alignment.bottomLeft,
              child: child,
            ),
          ),
          child: text,
        ),
      ),
    );
  }
}

/// Masks only the bottom edge, so tight tracking never shaves glyph sides.
class _BottomEdgeClipper extends CustomClipper<Rect> {
  const _BottomEdgeClipper();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(-size.width, -size.height, size.width * 2, size.height);

  @override
  bool shouldReclip(_BottomEdgeClipper oldClipper) => false;
}

/// Tween 0→1 that starts [delay] after [play] turns true.
class _DelayedTween extends StatefulWidget {
  const _DelayedTween({
    required this.play,
    required this.delay,
    required this.duration,
    required this.curve,
    required this.builder,
    required this.child,
  });

  final bool play;
  final Duration delay;
  final Duration duration;
  final Curve curve;
  final Widget Function(double t, Widget child) builder;
  final Widget child;

  @override
  State<_DelayedTween> createState() => _DelayedTweenState();
}

class _DelayedTweenState extends State<_DelayedTween>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final _curved = CurvedAnimation(
    parent: _controller,
    curve: widget.curve,
  );

  @override
  void initState() {
    super.initState();
    if (widget.play) _schedule();
  }

  @override
  void didUpdateWidget(covariant _DelayedTween oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.play && !oldWidget.play) _schedule();
  }

  void _schedule() {
    Future<void>.delayed(widget.delay, () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _curved.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _curved,
    child: widget.child,
    builder: (context, child) => widget.builder(_curved.value, child!),
  );
}

/// Slides up from behind a mask [delay]ms after the intro finishes.
class _Delayed extends StatelessWidget {
  const _Delayed({
    required this.play,
    required this.delay,
    required this.child,
  });

  final bool play;
  final int delay;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (context.reduceMotion) return child;
    return ClipRect(
      child: _DelayedTween(
        play: play,
        delay: Duration(milliseconds: delay),
        duration: const Duration(milliseconds: 1000),
        curve: AppCurves.power4Out,
        builder: (t, child) => FractionalTranslation(
          translation: Offset(0, 1.1 * (1 - t)),
          child: child,
        ),
        child: child,
      ),
    );
  }
}

/// Short positioning statement with an availability signal.
class _Intro extends StatelessWidget {
  const _Intro({required this.size, required this.alignEnd});

  final double size;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _PulseDot(),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Available for new projects',
                style: AppTypography.label(
                  TextStyle(
                    fontSize: size * 0.72,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: size * 0.7),
        Text(
          'I build fast, polished\ncross-platform apps that\n'
          'people love to use.',
          textAlign: alignEnd ? TextAlign.right : TextAlign.left,
          style: AppTypography.body(
            TextStyle(
              fontSize: size,
              height: 1.4,
              fontWeight: FontWeight.w400,
              letterSpacing: -size * 0.015,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}

class _Experience extends StatelessWidget {
  const _Experience({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      '${AppInfo.experience}+ years building\n'
      'Flutter apps for mobile,\nweb and more',
      style: AppTypography.body(
        TextStyle(
          fontSize: size,
          height: 1.3,
          fontWeight: FontWeight.w400,
          letterSpacing: -size * 0.015,
          color: AppColors.textPrimary,
        ),
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  const _PulseDot();

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot>
    with SingleTickerProviderStateMixin {
  late final _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (context.reduceMotion) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 12,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(painter: _PulsePainter(_c.value)),
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  _PulsePainter(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    canvas.drawCircle(
      c,
      3 + 6 * t,
      Paint()..color = AppColors.accent.withValues(alpha: 0.45 * (1 - t)),
    );
    canvas.drawCircle(c, 3.5, Paint()..color = AppColors.accent);
  }

  @override
  bool shouldRepaint(_PulsePainter old) => old.t != t;
}

/// `{ Scroll Down }`: the braces spread and turn accent on hover.
class _ScrollCue extends StatelessWidget {
  const _ScrollCue({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return HoverBuilder(
      onTap: () =>
          context.read<NavigationProvider>().scrollTo(AppSection.about),
      semanticLabel: 'Scroll down',
      builder: (context, hovered) {
        TextStyle style(Color color) => AppTypography.label(
          TextStyle(
            fontSize: size,
            fontWeight: FontWeight.w400,
            letterSpacing: -size * 0.01,
            color: color,
          ),
        );
        final brace = hovered ? AppColors.accent : AppColors.textPrimary;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('{', style: style(brace)),
            AnimatedPadding(
              duration: AppDurations.medium,
              curve: AppCurves.out,
              padding: EdgeInsets.symmetric(horizontal: hovered ? 12 : 5),
              child: Text('Scroll Down', style: style(AppColors.textPrimary)),
            ),
            Text('}', style: style(brace)),
          ],
        );
      },
    );
  }
}
