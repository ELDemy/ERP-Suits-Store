import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:suits_store/app/app.dart';
import 'package:suits_store/app/config/app_config.dart';
import 'package:suits_store/core/database/app_database.dart';
import 'package:suits_store/core/di/injection.dart';
import 'package:suits_store/features/catalog/demo_catalog.dart';
import 'package:suits_store/l10n/formatters.dart';
import 'package:suits_store/l10n/generated/app_localizations.dart';
import 'package:suits_store/shared/design_system/app_theme.dart';
import 'package:suits_store/shared/design_system/content_motion.dart';
import 'package:suits_store/shared/design_system/loading_skeleton.dart';
import 'package:suits_store/shared/design_system/page_content.dart';

const config = AppConfig(
  brandName: 'Five Star',
  logoAsset: 'assets/branding/five_star.jpg',
  compactLogoAsset: 'assets/branding/five_star_logo.jpg',
  showDemo: true,
);

void setWindowSize(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
}

Future<void> openApp(
  WidgetTester tester,
  Size size, {
  AppConfig appConfig = config,
}) async {
  setWindowSize(tester, size);
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
  final container = GetIt.asNewInstance();
  registerDependencies(container);
  container
    ..unregister<AppDatabase>()
    ..registerLazySingleton<AppDatabase>(
      AppDatabase.inMemory,
      dispose: (db) => db.close(),
    );
  addTearDown(() async => container.reset());
  await tester.pumpWidget(FiveStarApp(config: appConfig, container: container));
  if (appConfig.showDemo) {
    final context = tester.element(find.byType(Navigator).first);
    final assets = <String>{
      appConfig.logoAsset,
      ?appConfig.compactLogoAsset,
      for (final product in demoCatalog) product.photoAsset,
    };
    await tester.runAsync(
      () => Future.wait(
        assets.map((asset) => precacheImage(AssetImage(asset), context)),
      ),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  test('normalizes both Arabic digit ranges and preserves leading zeroes', () {
    expect(westernDigits('FS-٠۰۱٢'), 'FS-0012');
    expect(formatAmount(4800), '4,800');
  });

  testWidgets(
    'loading supports reduced motion and ends with the first result',
    (tester) async {
      Future<void> show({required bool loading, bool reduced = false}) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Builder(
              builder: (context) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: reduced),
                child: Scaffold(
                  body: PageContent(
                    title: 'Catalog',
                    loading: loading,
                    loadingLayout: LoadingLayout.catalog,
                    children: const [Text('Ready')],
                  ),
                ),
              ),
            ),
          ),
        );
      }

      await show(loading: true);
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.byType(ShaderMask), findsOneWidget);
      expect(find.text('Ready'), findsNothing);
      await show(loading: true, reduced: true);
      await tester.pumpAndSettle();
      expect(find.byType(LoadingSkeleton), findsOneWidget);
      expect(find.byType(ShaderMask), findsNothing);
      await show(loading: false);
      await tester.pumpAndSettle();
      expect(find.byType(Shimmer), findsNothing);
      expect(find.text('Ready'), findsOneWidget);
    },
  );

  testWidgets('rapid result fades honor reduced motion', (tester) async {
    Future<void> change(int revision, {bool reduced = false}) =>
        tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(disableAnimations: reduced),
            child: ContentFade(revision: revision, child: const SizedBox()),
          ),
        );
    await change(0);
    await change(1);
    await tester.pump(const Duration(milliseconds: 45));
    final opacity = tester
        .widget<FadeTransition>(find.byType(FadeTransition))
        .opacity;
    expect(opacity.value, inExclusiveRange(0.0, 1.0));
    await change(2);
    await tester.pumpAndSettle();
    expect(opacity.value, 1);
    await change(3, reduced: true);
    expect(opacity.value, 1);
  });

  testWidgets(
    'compact logo stays left, title stays right and search stays in the catalog',
    (tester) async {
      await openApp(tester, const Size(320, 760));
      expect(find.bySemanticsLabel(config.brandName), findsOneWidget);
      final search = find.byKey(const ValueKey('catalog-search'));
      final l10n = AppLocalizations.of(tester.element(search))!;
      final logo = find.bySemanticsLabel(config.brandName);
      final title = find.text(l10n.branch);
      expect(find.text(l10n.products), findsNothing);
      expect(tester.getCenter(logo).dx, lessThan(tester.getCenter(title).dx));
      expect(
        tester
            .widget<Image>(
              find.byWidgetPredicate(
                (w) => w is Image && w.semanticLabel == config.brandName,
              ),
            )
            .image,
        AssetImage(config.compactLogoAsset!),
      );
      expect(find.text(l10n.demo), findsNothing);
      expect(find.byTooltip(l10n.searchProducts), findsNothing);
      await tester.tap(search);
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(search).focusNode!.hasFocus, isTrue);
      final row = find.byKey(const ValueKey('catalog-chip-row'));
      final scrollable = find
          .descendant(of: row, matching: find.byType(Scrollable))
          .first;
      final position = tester.state<ScrollableState>(scrollable).position;
      expect(position.axisDirection, AxisDirection.left);
      await tester.drag(row, const Offset(240, 0));
      await tester.pumpAndSettle();
      expect(position.pixels, greaterThan(0));
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'compact layout supports enlarged text and recovers from an unknown route',
    (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await openApp(tester, const Size(320, 760));
      expect(find.text('الفرع الرئيسي'), findsOneWidget);
      expect(tester.takeException(), isNull);

      GoRouter.of(tester.element(find.text('الفرع الرئيسي')))
          .go('/unknown-demo-route');
      await tester.pumpAndSettle();
      expect(find.text('هذه الصفحة غير متاحة'), findsOneWidget);
      await tester.tap(find.text('العودة للرئيسية'));
      await tester.pumpAndSettle();
      expect(find.text('الفرع الرئيسي'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'More keeps Settings selected across resize and Back returns to the list',
    (tester) async {
      await openApp(tester, const Size(380, 760));
      for (final label in ['الرئيسية', 'المواعيد', 'كاشير', 'المزيد']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(find.text('الإعدادات'), findsNothing);
      await tester.tap(find.text('المزيد'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('الإعدادات'));
      await tester.pumpAndSettle();
      expect(find.text('اللغة'), findsOneWidget);

      setWindowSize(tester, const Size(1160, 840));
      await tester.pumpAndSettle();
      final more = find.widgetWithText(TextButton, 'المزيد');
      final button = tester.widget<TextButton>(more);
      expect(button.style!.backgroundColor!.resolve({}), AppColors.accent);
      expect(find.text('اللغة'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('اللغة'), findsNothing);
      expect(find.widgetWithText(ListTile, 'الإعدادات'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('Home preserves the search through details, locale and resize', (
    tester,
  ) async {
    await openApp(tester, const Size(1160, 840));
    expect(find.text('المنتجات'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('المنتجات'))),
      TextDirection.rtl,
    );

    final search = find.byKey(const ValueKey('catalog-search'));
    await tester.enterText(search, 'FS-1042');
    await tester.pumpAndSettle();
    expect(find.text('بدلة كحلي كلاسيك'), findsNothing);
    await tester.tap(find.text('سموكن أسود'));
    await tester.pumpAndSettle();
    expect(find.text('تفاصيل المنتج'), findsOneWidget);
    expect(find.text('اختيار المنتجات'), findsNothing);

    expect(find.text('English'), findsNothing);
    await tester.tap(find.text('المزيد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('اللغة'), findsOneWidget);
    expect(find.text('معاينة · بيانات تجريبية'), findsOneWidget);
    await tester.tap(find.text('English'));
    await tester.pumpAndSettle();
    setWindowSize(tester, const Size(320, 760));
    await tester.pumpAndSettle();
    expect(find.text('Appointments'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'More'), findsOneWidget);
    expect(tester.takeException(), isNull);
    expect(find.text('Preview · fictional data'), findsNothing);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Product details'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.text('Product details'))),
      TextDirection.ltr,
    );
    setWindowSize(tester, const Size(380, 760));
    await tester.pumpAndSettle();
    final back = find.byType(BackButton);
    final logo = find.bySemanticsLabel(config.brandName);
    expect(tester.getCenter(logo).dx, lessThan(72));
    expect(tester.getCenter(back).dx, greaterThan(330));
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(search).controller!.text, 'FS-1042');
    expect(find.text('Black tuxedo'), findsOneWidget);
    expect(find.text('Classic navy suit'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await openApp(tester, const Size(380, 760));
    expect(find.text('الفرع الرئيسي'), findsOneWidget);
  });

  testWidgets('dragging a code selects text while a click opens details', (
    tester,
  ) async {
    await openApp(tester, const Size(1160, 900));
    final code = find.text('FS-1042');
    final bounds = tester.getRect(code);
    await tester.dragFrom(
      bounds.centerLeft + const Offset(1, 0),
      Offset(bounds.width + 2, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    final paragraph = tester.renderObject<RenderParagraph>(
      find.descendant(of: code, matching: find.byType(RichText)),
    );
    expect(paragraph.selections.any((range) => !range.isCollapsed), isTrue);
    expect(find.text('تفاصيل المنتج'), findsNothing);
    await tester.tap(find.text('سموكن أسود'));
    await tester.pumpAndSettle();
    expect(find.text('تفاصيل المنتج'), findsOneWidget);
  });

  testWidgets('quick categories sync with the dialog and combine with rental', (
    tester,
  ) async {
    await openApp(tester, const Size(1440, 960));
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    final suits = find.widgetWithText(FilterChip, 'بدل');
    final shirts = find.widgetWithText(FilterChip, 'قمصان');
    final rent = find.widgetWithText(FilterChip, 'إيجار');
    expect(find.text('المنتجات: 12'), findsOneWidget);
    await tap(suits);
    expect(find.text('المنتجات: 4'), findsOneWidget);
    await tap(shirts);
    expect(find.text('المنتجات: 7'), findsOneWidget);
    await tap(rent);
    expect(find.text('المنتجات: 4'), findsOneWidget);
    expect(find.text('FS-1352'), findsOneWidget);
    expect(find.text('FS-2056'), findsNothing);
    await tap(rent);
    await tap(find.byKey(const ValueKey('catalog-filters')));
    final draftSuits = find.descendant(
      of: find.byType(AlertDialog),
      matching: suits,
    );
    expect(tester.widget<FilterChip>(draftSuits).selected, isTrue);
    await tap(draftSuits);
    await tap(find.text('تطبيق'));
    expect(tester.widget<FilterChip>(suits).selected, isFalse);
    expect(find.text('المنتجات: 3'), findsOneWidget);
    await tap(shirts);
    expect(find.text('المنتجات: 12'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('filters match within each group and discard cancelled changes', (
    tester,
  ) async {
    await openApp(tester, const Size(1160, 900));
    final search = find.byKey(const ValueKey('catalog-search'));
    final filters = find.byKey(const ValueKey('catalog-filters'));
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tester.enterText(search, 'FS-');
    await tester.pumpAndSettle();
    await tap(filters);
    for (final choice in ['بدل', 'قمصان', '52', '42']) {
      await tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilterChip, choice),
        ),
      );
    }
    await tap(find.text('تطبيق'));
    expect(find.text('FS-1042'), findsOneWidget);
    expect(find.text('FS-2031'), findsOneWidget);
    expect(find.text('FS-1186'), findsNothing);
    expect(find.text('FS-3077'), findsNothing);
    expect(find.text('4'), findsOneWidget);

    await tap(filters);
    await tap(find.text('إعادة ضبط'));
    await tap(find.text('إلغاء'));
    expect(find.text('FS-1186'), findsNothing);
    await tap(filters);
    await tap(find.widgetWithText(FilterChip, '42'));
    await tap(find.text('تطبيق'));
    expect(find.text('FS-2031'), findsNothing);
    expect(find.text('FS-1042'), findsOneWidget);
    await tap(filters);
    await tap(find.text('إعادة ضبط'));
    await tap(find.text('تطبيق'));
    expect(tester.widget<TextField>(search).controller!.text, 'FS-');
    expect(find.text('FS-1186'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Cashier keeps selected products hidden by filters and Home keeps its own query',
    (tester) async {
      await openApp(tester, const Size(1160, 900));
      final search = find.byKey(const ValueKey('catalog-search'));
      await tester.enterText(search, 'FS-2031');
      await tester.pumpAndSettle();
      await tester.tap(find.text('كاشير'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('اختيار المنتجات'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(search).controller!.text, isEmpty);
      await tester.tap(find.text('سموكن أسود'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, 'قمصان'));
      await tester.pumpAndSettle();
      expect(find.text('سموكن أسود'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('catalog-filters')));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilterChip, '42'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تطبيق'));
      await tester.pumpAndSettle();
      expect(find.text('سموكن أسود'), findsNothing);
      await tester.tap(find.text('قميص رسمي أبيض'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إضافة للكاشير'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('المزيد'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('كاشير'));
      await tester.pumpAndSettle();
      expect(find.text('سموكن أسود'), findsOneWidget);
      expect(find.text('قميص رسمي أبيض'), findsOneWidget);
      await tester.tap(find.text('الرئيسية'));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(search).controller!.text, 'FS-2031');
      expect(find.text('سموكن أسود'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'daily groups preserve independent send and receive choices across date changes',
    (tester) async {
      await openApp(tester, const Size(1160, 1300));
      Future<void> toggle(String id) async {
        final header = find.byKey(ValueKey(id));
        await tester.ensureVisible(header);
        await tester.pumpAndSettle();
        await tester.tap(header);
        await tester.pumpAndSettle();
      }

      await tester.tap(find.text('المواعيد').first);
      await tester.pumpAndSettle();
      await toggle('section-laundrySend');
      expect(find.text('إرسال إلى المغسلة'), findsNothing);
      expect(find.text('استلام من المغسلة'), findsOneWidget);
      expect(find.text('إرسال للخياط'), findsOneWidget);
      await toggle('section-tailoringReceive');
      expect(find.text('موعد انتهاء التعديلات'), findsNothing);
      await toggle('group-laundry');
      expect(find.text('استلام من المغسلة'), findsNothing);
      await toggle('group-laundry');
      expect(find.text('استلام من المغسلة'), findsOneWidget);
      expect(find.text('إرسال إلى المغسلة'), findsNothing);
      await toggle('group-fitting');
      expect(find.text('BK-1051'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('appointment-date')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('calendar-day-25')));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsNothing);
      await tester.tap(find.byKey(const ValueKey('appointment-date')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('calendar-day-23')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('section-tab-0')), findsNothing);
      expect(find.text('BK-1051'), findsNothing);
      expect(find.text('إرسال إلى المغسلة'), findsNothing);
      expect(find.text('موعد انتهاء التعديلات'), findsNothing);
      expect(find.text('استلام من المغسلة'), findsOneWidget);
      expect(find.text('إرسال للخياط'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'appointment day controls respect limits and calendar dismissal',
    (tester) async {
      await openApp(tester, const Size(320, 760));
      await tester.tap(find.text('المواعيد').first);
      await tester.pumpAndSettle();
      final date = find.byKey(const ValueKey('appointment-date'));
      final previous = find.byKey(const ValueKey('previous-day'));
      final next = find.byKey(const ValueKey('next-day'));
      expect(tester.getCenter(date).dx, closeTo(160, 1));
      expect(
        tester.getCenter(previous).dy,
        closeTo(tester.getCenter(next).dy, 1),
      );
      expect(
        find.descendant(of: date, matching: find.byType(Icon)),
        findsOneWidget,
      );
      String value() => tester
          .widget<Text>(find.descendant(of: date, matching: find.byType(Text)))
          .data!;
      final initial = value();
      await tester.tap(next);
      await tester.pumpAndSettle();
      expect(value(), isNot(initial));
      await tester.tap(previous);
      await tester.pumpAndSettle();
      expect(value(), initial);
      await tester.tap(date);
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(value(), initial);

      for (final day in [1, 31]) {
        await tester.tap(date);
        await tester.pumpAndSettle();
        final target = find.byKey(ValueKey('calendar-day-$day'));
        await tester.ensureVisible(target);
        await tester.pumpAndSettle();
        await tester.tap(target);
        await tester.pumpAndSettle();
        expect(
          tester.widget<IconButton>(day == 1 ? previous : next).onPressed,
          isNull,
        );
        expect(find.byType(AlertDialog), findsNothing);
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'appointments includes grouped send and receive rows with date selection',
    (tester) async {
      await openApp(tester, const Size(1160, 1050));
      await tester.tap(find.text('المواعيد').first);
      await tester.pumpAndSettle();
      expect(find.text('إرسال'), findsNWidgets(2));
      expect(find.text('استلام'), findsNWidgets(2));
      expect(find.text('موعد انتهاء التعديلات'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('appointment-date')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('calendar-day-25')));
      await tester.pumpAndSettle();
      expect(find.text('BK-1054'), findsOneWidget);
      expect(find.text('BK-1051'), findsNothing);
    },
  );

  testWidgets('compact Cashier picker adds one matching item to the cart', (
    tester,
  ) async {
    await openApp(tester, const Size(400, 820));
    await tester.tap(find.text('كاشير'));
    await tester.pumpAndSettle();
    expect(find.text('السلة فارغة'), findsOneWidget);
    await tester.tap(find.text('اختيار المنتجات'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('catalog-search')),
      'FS-1042',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('سموكن أسود'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إضافة للكاشير'));
    await tester.pumpAndSettle();
    expect(find.text('سموكن أسود'), findsOneWidget);
    expect(find.text('الإجمالي'), findsOneWidget);
    await tester.tap(find.text('إزالة'));
    await tester.pumpAndSettle();
    expect(find.text('السلة فارغة'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'release configuration opens the branded landing without demo navigation',
    (tester) async {
      await openApp(
        tester,
        const Size(1160, 840),
        appConfig: AppConfig.fromEnvironment(isRelease: true),
      );
      expect(find.text('Five Star'), findsOneWidget);
      expect(find.text('المنتجات'), findsNothing);
    },
  );
}
