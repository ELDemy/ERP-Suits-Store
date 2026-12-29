import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../shared/design_system/app_theme.dart';
import '../../../../shared/design_system/components/app_status_badge.dart';
import '../../../../shared/design_system/theme_extensions.dart';

final class _DemoBooking {
  const _DemoBooking(this.code, this.customer, this.time, this.tone);

  final String code;
  final String customer;
  final String time;
  final AppStatusTone tone;
}

/// Reference composition from COMPONENT_CATALOG.md: appointments list with a
/// selected booking and a long Arabic customer name across all three densities.
class PlaygroundReferenceList extends StatefulWidget {
  const PlaygroundReferenceList({super.key});

  @override
  State<PlaygroundReferenceList> createState() =>
      _PlaygroundReferenceListState();
}

class _PlaygroundReferenceListState extends State<PlaygroundReferenceList> {
  static const _items = [
    _DemoBooking('BK-2041', 'عبدالرحمن محمد إبراهيم الشاذلي المنصوري', '18:30', AppStatusTone.success),
    _DemoBooking('BK-2042', 'أحمد حسن سالم', '19:15', AppStatusTone.warning),
    _DemoBooking('BK-2043', 'كريم طارق محمود', '20:00', AppStatusTone.info),
  ];

  String _selectedCode = 'BK-2041';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final density = context.densityTokens;
    final semantic = context.semanticColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.playgroundReferenceList,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        SizedBox(height: density.itemGap),
        Container(
          decoration: BoxDecoration(
            borderRadius: panelRadius,
            border: Border.all(color: semantic.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < _items.length; i++) ...[
                if (i > 0) Divider(height: 1, color: semantic.border),
                _BookingRow(
                  booking: _items[i],
                  isSelected: _items[i].code == _selectedCode,
                  statusLabel: _statusLabel(l10n, _items[i].tone),
                  onTap: () => setState(() => _selectedCode = _items[i].code),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _statusLabel(AppLocalizations l10n, AppStatusTone tone) =>
      switch (tone) {
        AppStatusTone.success => l10n.confirmed,
        AppStatusTone.warning => l10n.awaitingReceipt,
        _ => l10n.inProgress,
      };
}

class _BookingRow extends StatelessWidget {
  const _BookingRow({
    required this.booking,
    required this.isSelected,
    required this.statusLabel,
    required this.onTap,
  });

  final _DemoBooking booking;
  final bool isSelected;
  final String statusLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final density = context.densityTokens;
    final semantic = context.semanticColors;
    return Material(
      color: isSelected
          ? semantic.alertBackground
          : Theme.of(context).colorScheme.surface,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(minHeight: density.minRowHeight),
          alignment: AlignmentDirectional.centerStart,
          padding: EdgeInsets.symmetric(
            horizontal: density.cardPadding,
            vertical: density.itemGap / 2,
          ),
          child: SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 12,
              runSpacing: 6,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      booking.customer,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight:
                            isSelected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        '${booking.code} · ${booking.time}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: semantic.subdued,
                        ),
                      ),
                    ),
                  ],
                ),
                AppStatusBadge(label: statusLabel, tone: booking.tone),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
