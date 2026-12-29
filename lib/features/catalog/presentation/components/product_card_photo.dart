import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/app_theme.dart';
import '../../../../shared/design_system/loading_skeleton.dart';
import '../../catalog_product.dart';

class ProductCardPhoto extends StatelessWidget {
  const ProductCardPhoto({
    super.key,
    required this.product,
    required this.selected,
    required this.zoomed,
    required this.gold,
    required this.duration,
  });

  final CatalogProduct product;
  final bool selected;
  final bool zoomed;
  final Color gold;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AspectRatio(
      aspectRatio: 1,
      child: ColoredBox(
        color: AppColors.photoBackdrop,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(
              child: AnimatedScale(
                scale: zoomed ? 1.06 : 1,
                duration: duration * 2,
                curve: Curves.easeOutCubic,
                child: Image.asset(
                  product.photoAsset,
                  frameBuilder: shimmerFrame,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            PositionedDirectional(
              top: 10,
              start: 10,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Text(
                    product.code,
                    textDirection: TextDirection.ltr,
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: 10,
              end: 10,
              child: AnimatedScale(
                scale: selected ? 1 : 0,
                duration: duration,
                curve: Curves.easeOutBack,
                child: selected
                    ? CircleAvatar(
                        radius: 15,
                        backgroundColor: gold,
                        child: Icon(
                          LucideIcons.check,
                          color: Colors.white,
                          size: 18,
                          semanticLabel: l10n.selected,
                        ),
                      )
                    : const SizedBox.square(dimension: 30),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

