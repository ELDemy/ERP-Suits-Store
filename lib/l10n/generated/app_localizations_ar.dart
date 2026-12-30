// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Five Star ERP';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get home => 'الرئيسية';

  @override
  String get appointments => 'المواعيد';

  @override
  String get cashier => 'كاشير';

  @override
  String get more => 'المزيد';

  @override
  String get products => 'المنتجات';

  @override
  String get storeManagement => 'إدارة المتجر';

  @override
  String get customers => 'العملاء';

  @override
  String get inventory => 'المخزون';

  @override
  String get preparation => 'التجهيز';

  @override
  String get purchasing => 'المشتريات';

  @override
  String get finance => 'الحسابات';

  @override
  String get administration => 'الإدارة';

  @override
  String get reports => 'التقارير';

  @override
  String get settings => 'الإعدادات';

  @override
  String get branch => 'الفرع الرئيسي';

  @override
  String get demo => 'معاينة · بيانات تجريبية';

  @override
  String get language => 'اللغة';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get toggleSidebar => 'طي أو توسيع القائمة';

  @override
  String get searchProducts => 'ابحث باسم المنتج أو الكود';

  @override
  String get productFilters => 'تصفية المنتجات';

  @override
  String get categories => 'التصنيفات';

  @override
  String get sizes => 'المقاسات';

  @override
  String get applyFilters => 'تطبيق';

  @override
  String get cancel => 'إلغاء';

  @override
  String get reset => 'إعادة ضبط';

  @override
  String filterCount(String count) {
    return 'عدد الخيارات المحددة: $count';
  }

  @override
  String get category => 'التصنيف';

  @override
  String get size => 'المقاس';

  @override
  String get color => 'اللون';

  @override
  String get code => 'الكود';

  @override
  String get suits => 'بدل';

  @override
  String get shirts => 'قمصان';

  @override
  String get shoes => 'أحذية';

  @override
  String get accessories => 'إكسسوارات';

  @override
  String get oneSize => 'موحد';

  @override
  String get salePrice => 'سعر البيع';

  @override
  String get rentalPrice => 'سعر الإيجار';

  @override
  String get rent => 'إيجار';

  @override
  String get currency => 'ج.م.';

  @override
  String get noProducts => 'لا توجد منتجات تطابق البحث';

  @override
  String get clearFilters => 'إعادة ضبط الفلاتر';

  @override
  String get productDetails => 'تفاصيل المنتج';

  @override
  String get backToProducts => 'العودة للمنتجات';

  @override
  String get bookingCalendar => 'تقويم الحجوزات';

  @override
  String get fittings => 'البروفات';

  @override
  String get deliveries => 'التسليم للعملاء';

  @override
  String get returns => 'الاستلام من العملاء';

  @override
  String get laundry => 'المغسلة';

  @override
  String get tailoring => 'الخياط';

  @override
  String get send => 'إرسال';

  @override
  String get receive => 'استلام';

  @override
  String get noAppointments => 'لا توجد مواعيد';

  @override
  String get scheduled => 'مجدول';

  @override
  String get confirmed => 'مؤكد';

  @override
  String get readyDelivery => 'جاهز للتسليم';

  @override
  String get awaitingReceipt => 'بانتظار الاستلام';

  @override
  String get readyReceipt => 'جاهز للاستلام';

  @override
  String get inProgress => 'قيد التنفيذ';

  @override
  String get previousDay => 'اليوم السابق';

  @override
  String get nextDay => 'اليوم التالي';

  @override
  String get pickProducts => 'اختيار المنتجات';

  @override
  String get backToCashier => 'رجوع للكاشير';

  @override
  String get addToCashier => 'إضافة للكاشير';

  @override
  String get emptyCart => 'السلة فارغة';

  @override
  String get remove => 'إزالة';

  @override
  String get total => 'الإجمالي';

  @override
  String get missingPage => 'هذه الصفحة غير متاحة';

  @override
  String get backHome => 'العودة للرئيسية';

  @override
  String get selectProduct => 'اختيار المنتج';

  @override
  String get selected => 'تم الاختيار';

  @override
  String get appointmentTime => 'الوقت';

  @override
  String productCount(String count) {
    return 'المنتجات: $count';
  }

  @override
  String selectedCount(String count) {
    return 'تم اختيار $count من المنتجات';
  }

  @override
  String get displayDensity => 'كثافة العرض';

  @override
  String get densityCompact => 'مدمج';

  @override
  String get densityComfortable => 'عادي';

  @override
  String get densitySpacious => 'واسع';

  @override
  String get componentPlayground => 'معرض المكونات';

  @override
  String get playgroundBrand => 'الهوية';

  @override
  String get playgroundActions => 'الأزرار والحالات';

  @override
  String get playgroundPrimary => 'إجراء رئيسي';

  @override
  String get playgroundSecondary => 'إجراء ثانوي';

  @override
  String get playgroundDestructive => 'حذف تجريبي';

  @override
  String get playgroundLoading => 'تبديل التحميل';

  @override
  String get playgroundDisabled => 'معطل';

  @override
  String get statusError => 'يحتاج مراجعة';

  @override
  String get playgroundFields => 'الحقول';

  @override
  String get playgroundCustomerName => 'اسم العميل';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get playgroundPhone => 'رقم الهاتف';

  @override
  String get invalidPhoneNumber =>
      'يجب أن يبدأ رقم الهاتف بـ 01 ويتكون من 11 رقماً';

  @override
  String get playgroundAmount => 'المبلغ';

  @override
  String get playgroundQuantity => 'الكمية';

  @override
  String get decreaseQuantity => 'تقليل الكمية';

  @override
  String get increaseQuantity => 'زيادة الكمية';

  @override
  String get playgroundSubmit => 'حفظ تجريبي';

  @override
  String playgroundSubmitted(String amount) {
    return 'تم الحفظ التجريبي: $amount';
  }

  @override
  String get playgroundOverlays => 'النوافذ والحالات';

  @override
  String get playgroundConfirm => 'نافذة تأكيد';

  @override
  String get playgroundDialogMessage => 'اضغط Esc للإغلاق بدون تأكيد.';

  @override
  String get playgroundOpenSheet => 'فتح لوحة جانبية / سفلية';

  @override
  String get playgroundSheetBody =>
      'تظهر كلوحة جانبية على الشاشات العريضة وكورقة سفلية على الشاشات الضيقة.';

  @override
  String get close => 'إغلاق';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get playgroundEmptyTitle => 'لا توجد سجلات حالياً';

  @override
  String get playgroundEmptyMessage => 'هذا نموذج للحالة الفارغة.';

  @override
  String get playgroundErrorTitle => 'تعذر تحميل البيانات';

  @override
  String get playgroundErrorMessage =>
      'هذا نموذج لحالة الخطأ مع إعادة المحاولة.';

  @override
  String get playgroundReferenceList => 'نموذج المواعيد';

  @override
  String get errorGeneric => 'حدث خطأ غير متوقع، حاول مرة أخرى';

  @override
  String get errorNotFound => 'العنصر المطلوب غير موجود';

  @override
  String errorDuplicateBarcode(String barcode) {
    return 'الباركود $barcode مستخدم بالفعل';
  }

  @override
  String errorRentalOverlap(String from, String to) {
    return 'هذه القطعة محجوزة بالفعل من $from إلى $to';
  }

  @override
  String errorHandoverGate(String balance) {
    return 'لا يمكن التسليم قبل سداد المتبقي ($balance ج.م.) وتحصيل التأمين';
  }

  @override
  String get errorInvalidState => 'لا يمكن تنفيذ هذا الإجراء في الحالة الحالية';

  @override
  String get errorNoInternet => 'لا يوجد اتصال بالإنترنت';

  @override
  String get errorTimeout => 'انتهت مهلة الاتصال، حاول مرة أخرى';

  @override
  String get errorUnauthorized => 'يرجى تسجيل الدخول للمتابعة';

  @override
  String get errorForbidden => 'ليست لديك صلاحية لهذا الإجراء';

  @override
  String get errorConflict => 'يوجد تعارض مع بيانات أخرى، يرجى المراجعة';

  @override
  String get errorInvalidAmount => 'قيمة المبلغ غير صحيحة';

  @override
  String get errorInvalidDiscount => 'قيمة الخصم غير صحيحة';

  @override
  String get errorInvalidInput => 'البيانات المدخلة غير صحيحة';

  @override
  String get errorMedia => 'تعذر حفظ أو قراءة الملف';

  @override
  String get errorDatabaseConstraint => 'تعارض في قيود البيانات المحلية';

  @override
  String get errorDatabaseFull => 'مساحة التخزين ممتلئة';

  @override
  String get errorDatabaseCorrupt => 'تعذر قراءة قاعدة البيانات المحلية';

  @override
  String get errorDatabaseIo => 'خطأ أثناء الكتابة إلى التخزين المحلي';

  @override
  String get errorSyncNotProvisioned =>
      'الجهاز غير مهيأ بعد لإصدار الفواتير أو الباركود';

  @override
  String get errorDeviceRevoked =>
      'تم إيقاف هذا الجهاز من المزامنة، يرجى مراجعة الإدارة';

  @override
  String get errorInvalidCredentials => 'بيانات الدخول غير صحيحة';

  @override
  String get errorEmployeeNotLinked => 'هذا الحساب غير مرتبط بموظف نشط';

  @override
  String get errorPinNotConfigured =>
      'لم يتم تعيين رمز دخول محلي لهذا الموظف على هذا الجهاز بعد';

  @override
  String errorPinLocked(int seconds) {
    return 'تم إيقاف المحاولة مؤقتًا، حاول بعد $seconds ثانية';
  }

  @override
  String get errorSyncNotConfigured =>
      'المزامنة السحابية غير مهيأة في هذا الإصدار';

  @override
  String get signIn => 'تسجيل الدخول';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signInAgain => 'إعادة تسجيل الدخول';

  @override
  String get signInSubtitle => 'اختر طريقة الدخول للمتابعة';

  @override
  String get authTabEmail => 'البريد الإلكتروني';

  @override
  String get authTabUsername => 'اسم المستخدم';

  @override
  String get authMethodPassword => 'كلمة المرور';

  @override
  String get authMethodPin => 'رمز PIN';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get usernameLabel => 'اسم المستخدم';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get pinLabel => 'رمز PIN (من 4 إلى 6 أرقام)';

  @override
  String get confirmPinLabel => 'تأكيد رمز PIN';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get setPinTitle => 'تعيين رمز دخول سريع';

  @override
  String get setPinSubtitle =>
      'يُستخدم للدخول السريع والعمل بدون إنترنت وتتم مزامنته بين أجهزتك';

  @override
  String get setOrChangePin => 'تعيين / تغيير رمز PIN';

  @override
  String get savePin => 'حفظ الرمز';

  @override
  String get skipForNow => 'تخطي الآن';

  @override
  String get pinSaved => 'تم حفظ رمز الدخول بنجاح';

  @override
  String get pinMismatch => 'رمزا الدخول غير متطابقين';

  @override
  String get pinInvalidLength => 'أدخل رمزًا من 4 إلى 6 أرقام';

  @override
  String get accountAndSync => 'الحساب والمزامنة';

  @override
  String get notSignedIn => 'غير مسجل الدخول';

  @override
  String get deviceLabel => 'الجهاز';

  @override
  String get deviceNameLabel => 'اسم الجهاز';

  @override
  String deviceNumberValue(String number) {
    return 'جهاز رقم $number';
  }

  @override
  String get deviceNotRegistered => 'الجهاز غير مسجل بعد';

  @override
  String get registerDevice => 'تسجيل الجهاز';

  @override
  String get syncNow => 'مزامنة الآن';

  @override
  String get syncing => 'جارٍ المزامنة...';

  @override
  String lastSyncedAt(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get neverSynced => 'لم تتم المزامنة بعد';

  @override
  String pendingChangesCount(int count) {
    return 'تغييرات معلقة: $count';
  }

  @override
  String failedChangesCount(int count) {
    return 'تغييرات متوقفة: $count';
  }

  @override
  String pendingFilesCount(int count) {
    return 'ملفات بانتظار الرفع: $count';
  }

  @override
  String syncSummary(int pushed, int pulled, int files) {
    return 'تم رفع $pushed وتحديث $pulled سجل ورفع $files ملف';
  }

  @override
  String get syncNeedsReauth =>
      'انتهت جلسة السحابة — يمكنك العمل محليًا، وأعد تسجيل الدخول للمزامنة';

  @override
  String get syncUnlockedOffline => 'تم فتح التطبيق بدون إنترنت';

  @override
  String get syncRegisteredSuccess => 'تم تسجيل الجهاز بنجاح';
}
