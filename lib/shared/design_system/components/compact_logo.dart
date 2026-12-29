import 'package:material_ui/material_ui.dart';

import '../app_theme.dart';

class CompactLogo extends StatelessWidget {
  const CompactLogo({super.key, required this.logo});

  final Widget logo;

  @override
  Widget build(BuildContext context) {
    final reduced = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: reduced ? 1.0 : 0.0, end: 1.0),
      duration: reduced ? Duration.zero : const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      child: Container(
        width: 66,
        height: 44,
        padding: const EdgeInsets.fromLTRB(1, 1, 1, 2),
        decoration: const BoxDecoration(
          borderRadius: panelRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xfff4dfb4), AppColors.accent, AppColors.gold],
          ),
          boxShadow: [
            BoxShadow(color: Color(0xff594422), offset: Offset(0, 2)),
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 6,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: const BoxDecoration(
            color: Colors.black,
            borderRadius: BorderRadius.all(Radius.circular(10)),
          ),
          foregroundDecoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0x38ffffff),
                Colors.transparent,
                Color(0x18ffffff),
              ],
              stops: [0, 0.46, 1],
            ),
          ),
          child: logo,
        ),
      ),
      builder: (_, progress, child) => Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.002)
          ..rotateX((1 - progress) * -0.24)
          ..rotateY((1 - progress) * 0.28),
        child: child,
      ),
    );
  }
}

