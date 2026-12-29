import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:suits_store/shared/design_system/app_theme.dart';
import 'package:suits_store/shared/design_system/brand_config.dart';
import 'package:suits_store/shared/design_system/components/app_button.dart';
import 'package:suits_store/shared/design_system/components/app_confirm_dialog.dart';
import 'package:suits_store/shared/design_system/components/app_overlay_sheet.dart';
import 'package:suits_store/shared/design_system/components/app_quantity_field.dart';
import 'package:suits_store/shared/design_system/components/app_status_badge.dart';
import 'package:suits_store/shared/design_system/density/display_density.dart';

Widget _wrap({
  required Widget child,
  BrandConfig brand = BrandConfig.fiveStar,
  DisplayDensity density = DisplayDensity.comfortable,
  TextDirection direction = TextDirection.rtl,
}) => ScreenUtilInit(
  designSize: const Size(1920, 1080),
  builder: (_, _) => MaterialApp(
    theme: buildAppTheme(brand: brand, density: density),
    home: Directionality(
      textDirection: direction,
      child: Scaffold(body: child),
    ),
  ),
);

void main() {
  testWidgets('AppButton propagates alternate brand color and guards loading', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _wrap(
        brand: BrandConfig.sampleAlternate,
        child: Column(
          children: [
            AppButton(label: 'Save', onPressed: () => taps++),
            AppButton(
              label: 'Busy',
              isLoading: true,
              onPressed: () => taps++,
            ),
          ],
        ),
      ),
    );
    final buttons = tester.widgetList<FilledButton>(find.byType(FilledButton));
    expect(
      buttons.first.style?.backgroundColor?.resolve({}),
      BrandConfig.sampleAlternate.ink,
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.tap(find.text('Busy'));
    expect(taps, 0);
    await tester.tap(find.text('Save'));
    expect(taps, 1);
  });

  testWidgets('AppConfirmDialog dismisses with false on Escape key', (
    tester,
  ) async {
    bool? result;
    await tester.pumpWidget(
      _wrap(
        child: Builder(
          builder: (context) => AppButton(
            label: 'Open',
            onPressed: () async {
              result = await showAppConfirmDialog(
                context: context,
                title: 'Confirm',
                message: 'Press Escape',
                confirmLabel: 'Yes',
                cancelLabel: 'No',
              );
            },
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(find.text('Confirm'), findsNothing);
    expect(result, isFalse);
  });

  testWidgets(
    'showAppOverlaySheet renders bottom sheet below 720 and side panel at >=720',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });
      tester.view.devicePixelRatio = 1.0;

      // Compact: modal bottom sheet
      tester.view.physicalSize = const Size(400, 800);
      await tester.pumpWidget(
        _wrap(
          child: Builder(
            builder: (context) => AppButton(
              label: 'Sheet',
              onPressed: () => showAppOverlaySheet<void>(
                context: context,
                title: 'Details',
                closeTooltip: 'Close',
                builder: (_) => const Text('Sheet body'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Sheet'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      // Wide: directional side panel
      tester.view.physicalSize = const Size(1024, 768);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sheet'));
      await tester.pumpAndSettle();
      expect(find.byType(BottomSheet), findsNothing);
      expect(find.text('Sheet body'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Sheet body'), findsNothing);
    },
  );

  testWidgets('AppQuantityField clamps between min and max', (tester) async {
    var value = 2;
    await tester.pumpWidget(
      _wrap(
        child: StatefulBuilder(
          builder: (context, setState) => AppQuantityField(
            label: 'Qty',
            value: value,
            min: 1,
            max: 3,
            decrementTooltip: 'Dec',
            incrementTooltip: 'Inc',
            onChanged: (next) => setState(() => value = next),
          ),
        ),
      ),
    );
    await tester.tap(find.byIcon(LucideIcons.plus));
    await tester.pumpAndSettle();
    expect(value, 3);
    expect(
      tester.widget<IconButton>(find.widgetWithIcon(IconButton, LucideIcons.plus)).onPressed,
      isNull,
    );
    await tester.tap(find.byIcon(LucideIcons.minus));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(LucideIcons.minus));
    await tester.pumpAndSettle();
    expect(value, 1);
    expect(
      tester.widget<IconButton>(find.widgetWithIcon(IconButton, LucideIcons.minus)).onPressed,
      isNull,
    );
  });

  testWidgets('AppStatusBadge pairs icon and label', (tester) async {
    await tester.pumpWidget(
      _wrap(
        child: const AppStatusBadge(
          label: 'Confirmed',
          tone: AppStatusTone.success,
        ),
      ),
    );
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.byIcon(LucideIcons.circleCheck), findsOneWidget);
  });
}

