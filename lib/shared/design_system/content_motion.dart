import 'package:material_ui/material_ui.dart';

// Keep a single live child so rapid changes never duplicate keys or focus nodes.
class ContentFade extends StatefulWidget {
  const ContentFade({
    super.key,
    required this.revision,
    required this.child,
    this.duration = const Duration(milliseconds: 140),
  });

  final Object revision;
  final Widget child;
  final Duration duration;

  @override
  State<ContentFade> createState() => _ContentFadeState();
}

class _ContentFadeState extends State<ContentFade>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, value: 1);
  late final _opacity = _controller.drive(CurveTween(curve: Curves.easeOut));
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced) _controller.value = 1;
  }

  @override
  void didUpdateWidget(ContentFade oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_reduced && oldWidget.revision != widget.revision) {
      _controller.duration = widget.duration;
      _controller.forward(from: 0.25);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      FadeTransition(opacity: _opacity, child: widget.child);
}

class ScreenFadeTransitions extends PageTransitionsBuilder {
  const ScreenFadeTransitions();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 180);

  @override
  Duration get reverseTransitionDuration => transitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return FadeTransition(
      opacity: animation.drive(CurveTween(curve: Curves.easeOut)),
      child: child,
    );
  }
}
