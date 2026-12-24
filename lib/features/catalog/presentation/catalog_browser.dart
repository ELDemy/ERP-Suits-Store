import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/formatters.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/design_system/app_theme.dart';
import '../../../shared/design_system/page_content.dart';
import '../../../shared/design_system/content_motion.dart';
import '../../../shared/design_system/loading_skeleton.dart';
import '../catalog_product.dart';
import 'catalog_filter_dialog.dart';

class CatalogBrowser extends StatefulWidget {
  const CatalogBrowser({
    super.key,
    required this.title,
    required this.products,
    required this.onProduct,
    this.selectedCodes,
    this.onBack,
    this.actions = const [],
  });

  final String title;
  final List<CatalogProduct> products;
  final ValueChanged<CatalogProduct> onProduct;
  final Set<String>? selectedCodes;
  final List<Widget> actions;
  final VoidCallback? onBack;

  @override
  State<CatalogBrowser> createState() => _CatalogBrowserState();
}

class _CatalogBrowserState extends State<CatalogBrowser> {
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  final _chips = ScrollController();
  CatalogFilters _filters = const CatalogFilters();
  bool _rentOnly = false;

  bool get _isNarrowed =>
      _search.text.isNotEmpty || _rentOnly || _filters.count > 0;

  Future<void> _editFilters() async {
    final filters = await showDialog<CatalogFilters>(
      context: context,
      builder: (_) => CatalogFilterDialog(
        applied: _filters,
        sizes: widget.products.map((product) => product.size).toSet(),
      ),
    );
    if (mounted && filters != null) setState(() => _filters = filters);
  }

  void _reset() {
    setState(() {
      _search.clear();
      _rentOnly = false;
      _filters = const CatalogFilters();
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _searchFocus.dispose();
    _chips.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final query = westernDigits(_search.text.trim().toLowerCase());
    final matches = widget.products.where((product) {
      final searchable = '${product.code} ${product.nameAr} ${product.nameEn}'
          .toLowerCase();
      return searchable.contains(query) &&
          (!_rentOnly || product.rentalPrice != null) &&
          _filters.matches(product);
    }).toList();

    // Desktop: Ctrl+F focuses the search field, Esc clears it.
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true):
            _searchFocus.requestFocus,
        const SingleActivator(LogicalKeyboardKey.escape): () =>
            setState(_search.clear),
      },
      child: Focus(
        autofocus: true,
        child: PageContent(
          title: widget.title,
          loadingLayout: LoadingLayout.catalog,
          compactSubtitle: widget.onBack == null ? l10n.branch : null,
          compactAction: widget.onBack == null
              ? IconButton(
                  tooltip: l10n.searchProducts,
                  icon: const Icon(LucideIcons.search),
                  onPressed: () {
                    _searchFocus.requestFocus();
                    final field = _searchFocus.context;
                    if (field != null) Scrollable.ensureVisible(field);
                  },
                )
              : BackButton(onPressed: widget.onBack),
          actions: [
            Text(
              l10n.productCount(matches.length.toString()),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            ...widget.actions,
          ],
          children: [
            SelectionContainer.disabled(child: _buildToolbar(context, l10n)),
            const SizedBox(height: 12),
            SelectionContainer.disabled(
              child: ScrollConfiguration(
                behavior: ScrollConfiguration.of(context).copyWith(
                  dragDevices: {
                    ...ScrollConfiguration.of(context).dragDevices,
                    PointerDeviceKind.mouse,
                  },
                ),
                child: SingleChildScrollView(
                  key: const ValueKey('catalog-chip-row'),
                  controller: _chips,
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    spacing: 8,
                    children: [
                  _CatalogChip(
                    label: l10n.rent,
                    icon: LucideIcons.keyRound,
                    selected: _rentOnly,
                    onSelected: (value) => setState(() => _rentOnly = value),
                  ),
                  for (final category in ProductCategory.values)
                    _CatalogChip(
                      label: category.label(l10n),
                      icon: switch (category) {
                        ProductCategory.suit => LucideIcons.briefcaseBusiness,
                        ProductCategory.shirt => LucideIcons.shirt,
                        ProductCategory.shoe => LucideIcons.footprints,
                        ProductCategory.accessory => LucideIcons.watch,
                      },
                      selected: _filters.categories.contains(category),
                      onSelected: (selected) => setState(() {
                        _filters = _filters.withCategory(category, selected);
                      }),
                    ),

                  if (_isNarrowed)
                    TextButton.icon(
                      onPressed: _reset,
                      icon: const Icon(LucideIcons.rotateCcw, size: 16),
                      label: Text(l10n.clearFilters),
                    ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ContentFade(
              revision: Object.hashAll(matches.map((product) => product.code)),
              child: matches.isEmpty ?
              _EmptyState(
                message: l10n.noProducts,
                actionLabel: l10n.clearFilters,
                onReset: _isNarrowed ? _reset : null,
              )
            : _buildGrid(matches),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToolbar(BuildContext context, AppLocalizations l10n) {
    final filtered = _filters.count > 0;

    return Row(
      children: [
        Expanded(
          child: TextField(
            key: const ValueKey('catalog-search'),
            controller: _search,
            focusNode: _searchFocus,
            textInputAction: TextInputAction.search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: l10n.searchProducts,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              prefixIcon: const Icon(LucideIcons.search, size: 19),
              suffixIcon: _search.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: MaterialLocalizations.of(context)
                          .clearButtonTooltip,
                      onPressed: () => setState(_search.clear),
                      icon: const Icon(LucideIcons.x, size: 18),
                    ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton.outlined(
          key: const ValueKey('catalog-filters'),
          tooltip: l10n.productFilters,
          onPressed: _editFilters,
          style: IconButton.styleFrom(
            minimumSize: const Size(52, 52),
            shape: const RoundedRectangleBorder(borderRadius: panelRadius),
            backgroundColor: filtered
                ? AppColors.alertBackground
                : Colors.white,
            side: BorderSide(
              color: filtered ? AppColors.gold : AppColors.border,
            ),
          ),
          icon: Badge(
            isLabelVisible: filtered,
            backgroundColor: Theme.of(context).colorScheme.secondary,
            textColor: Colors.white,
            label: Text(
              '${_filters.count}',
              semanticsLabel: l10n.filterCount('${_filters.count}'),
            ),
            child: const Icon(LucideIcons.slidersHorizontal, size: 20),
          ),
        ),
      ],
    );
  }

  Widget _buildGrid(List<CatalogProduct> matches) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        final maxWidth = constraints.maxWidth;
        // Keep desktop cards at least 230 logical pixels wide.
        final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
        final columns = switch (maxWidth / textScale.clamp(1.0, 2.0)) {
          < 285 => 1,
          < 722 => 2,
          < 968 => 3,
          < 1460 => 4,
          _ => 5,
        };
        final width = (maxWidth - (columns - 1) * gap) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final product in matches)
              SizedBox(
                key: ValueKey('slot-${product.code}'),
                width: width,
                child: _FadeIn(
                  child: _ProductCard(
                    key: ValueKey(product.code),
                    product: product,
                    selected: widget.selectedCodes?.contains(product.code),
                    onPressed: () => widget.onProduct(product),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _CatalogChip extends StatelessWidget {
  const _CatalogChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final gold = theme.colorScheme.secondary;
    return FilterChip(
      avatar: Icon(
        selected ? LucideIcons.check : icon,
        size: 16,
        color: selected ? gold : AppColors.subdued,
      ),
      showCheckmark: false,
      label: Text(label),
      labelStyle: theme.textTheme.labelLarge?.copyWith(
        color: selected ? gold : theme.colorScheme.onSurface,
      ),
      selected: selected,
      onSelected: onSelected,
    );
  }
}

Duration _motion(BuildContext context, [int milliseconds = 180]) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : Duration(milliseconds: milliseconds);

class _FadeIn extends StatelessWidget {
  const _FadeIn({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: _motion(context, 280),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 12 * (1 - value)),
          child: child,
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.message,
    required this.actionLabel,
    required this.onReset,
  });

  final String message;
  final String actionLabel;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return _FadeIn(
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 56),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.alertBackground,
                child: Icon(LucideIcons.searchX, size: 28),
              ),
              const SizedBox(height: 16),
              Text(message, style: Theme.of(context).textTheme.titleMedium),
              if (onReset != null) ...[
                const SizedBox(height: 12),
                SelectionContainer.disabled(
                  child: OutlinedButton.icon(
                    onPressed: onReset,
                    icon: const Icon(LucideIcons.rotateCcw, size: 16),
                    label: Text(actionLabel),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatefulWidget {
  const _ProductCard({
    super.key,
    required this.product,
    required this.selected,
    required this.onPressed,
  });

  final CatalogProduct product;
  final bool? selected;
  final VoidCallback onPressed;

  @override
  State<_ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<_ProductCard> {
  bool _hovered = false;
  bool _focused = false;
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final product = widget.product;
    final selected = widget.selected == true;
    final rental = product.rentalPrice;
    final gold = theme.colorScheme.secondary;
    final active = _hovered || _focused;
    final emphasized = _focused || selected;
    final duration = _motion(context);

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
                    _buildPhoto(context, l10n, gold, duration),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            product.name(l10n),
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${l10n.size} ${product.sizeLabel(l10n)} · ${product.color(l10n)}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.subdued,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '${formatAmount(product.salePrice)} ${l10n.currency}',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: gold,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 2),
                          // Reserve the rental line on sale-only cards.
                          Visibility(
                            visible: rental != null,
                            maintainSize: true,
                            maintainAnimation: true,
                            maintainState: true,
                            child: Text(
                              rental == null
                                  ? ''
                                  : '${l10n.rent} ${formatAmount(rental)} ${l10n.currency}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: AppColors.subdued,
                              ),
                            ),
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
      ),
    );
  }

  Widget _buildPhoto(
    BuildContext context,
    AppLocalizations l10n,
    Color gold,
    Duration duration,
  ) {
    return AspectRatio(
      aspectRatio: 1,
      child: ColoredBox(
        color: AppColors.photoBackdrop,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRect(
              child: AnimatedScale(
                scale: _hovered || _focused ? 1.06 : 1,
                duration: duration * 2,
                curve: Curves.easeOutCubic,
                child: Image.asset(
                  widget.product.photoAsset,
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
                    widget.product.code,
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
                scale: widget.selected == true ? 1 : 0,
                duration: duration,
                curve: Curves.easeOutBack,
                child: widget.selected == true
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
