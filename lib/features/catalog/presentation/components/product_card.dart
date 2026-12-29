import 'package:material_ui/material_ui.dart';

import '../../../../shared/design_system/app_theme.dart';
import '../../catalog_product.dart';
import 'product_card_details.dart';
import 'product_card_photo.dart';

class ProductCard extends StatefulWidget {
  const ProductCard({
    super.key,
    required this.product,
    required this.selected,
    required this.onPressed,
  });

  final CatalogProduct product;
  final bool? selected;
  final VoidCallback onPressed;

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = widget.product;
    final selected = widget.selected == true;
    final gold = theme.colorScheme.secondary;
    final active = _hovered || _focused;
    final emphasized = _focused || selected;
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);

    return MergeSemantics(
      child: Semantics(
        selected: widget.selected,
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1,
          duration: duration,
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: duration,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.alertBackground
                  : theme.colorScheme.surface,
              borderRadius: panelRadius,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: active ? 0.14 : 0.04),
                  blurRadius: active ? 20 : 6,
                  offset: Offset(0, active ? 8 : 2),
                ),
              ],
            ),
            // Drawn on top, so a thicker border never shifts the content.
            foregroundDecoration: BoxDecoration(
              borderRadius: panelRadius,
              border: Border.all(
                width: emphasized ? 2 : 1,
                color: emphasized
                    ? gold
                    : (_hovered ? AppColors.accent : AppColors.border),
              ),
            ),
            // Keep text in the hit-test path for drag selection.
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: widget.onPressed,
                onHover: (value) => setState(() => _hovered = value),
                onFocusChange: (value) => setState(() => _focused = value),
                onHighlightChanged: (value) => setState(() => _pressed = value),
                splashColor: AppColors.accent.withValues(alpha: 0.18),
                highlightColor: AppColors.accent.withValues(alpha: 0.08),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ProductCardPhoto(
                      product: product,
                      selected: selected,
                      zoomed: active,
                      gold: gold,
                      duration: duration,
                    ),
                    ProductCardDetails(product: product, gold: gold),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
