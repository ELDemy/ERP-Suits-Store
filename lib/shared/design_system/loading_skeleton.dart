import 'package:material_ui/material_ui.dart';

import '../../l10n/generated/app_localizations.dart';
import 'app_theme.dart';

enum LoadingLayout { list, catalog, schedule, details, preferences }

class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton(this.layout, {super.key});

  final LoadingLayout layout;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < compactWidth;
    final rows = switch (layout) {
      LoadingLayout.schedule => 5,
      LoadingLayout.preferences => 2,
      LoadingLayout.details => 4,
      LoadingLayout.list => 3,
      LoadingLayout.catalog => 0,
    };
    return Semantics(
      liveRegion: true,
      label: AppLocalizations.of(context)!.loading,
      child: Shimmer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            if (layout == LoadingLayout.details) const _Block(height: 200),
            if (layout == LoadingLayout.catalog) ...[
              const _Block(height: 52),
              const _Block(height: 36),
              for (var row = 0; row < 2; row++)
                Row(
                  spacing: 12,
                  children: [
                    for (var i = 0; i < (compact ? 2 : 4); i++)
                      const Expanded(child: _Block(height: 188)),
                  ],
                ),
            ],
            for (var i = 0; i < rows; i++)
              _Block(height: layout == LoadingLayout.schedule ? 84 : 48),
          ],
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.height});
  final double height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: const BoxDecoration(
      color: AppColors.border,
      borderRadius: panelRadius,
    ),
  );
}

// Preserve the image's layout until its first decoded frame is available.
Widget shimmerFrame(
  BuildContext context,
  Widget child,
  int? frame,
  bool synchronous,
) {
  if (synchronous || frame != null) return child;
  return Stack(
    fit: StackFit.passthrough,
    children: [
      Opacity(opacity: 0, child: child),
      const Positioned.fill(
        child: Shimmer(child: ColoredBox(color: AppColors.border)),
      ),
    ],
  );
}

class Shimmer extends StatefulWidget {
  const Shimmer({super.key, required this.child});
  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final _cycle = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _cycle.stop();
    } else if (!_cycle.isAnimating) {
      _cycle.repeat();
    }
  }

  @override
  void dispose() {
    _cycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return widget.child;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return AnimatedBuilder(
      animation: _cycle,
      child: widget.child,
      builder: (context, child) {
        final x = (rtl ? -1 : 1) * (4 * _cycle.value - 2);
        return ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(x - 0.8, -0.1),
            end: Alignment(x + 0.8, 0.1),
            colors: const [
              Colors.transparent,
              Color(0x99ffffff),
              Colors.transparent,
            ],
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}
