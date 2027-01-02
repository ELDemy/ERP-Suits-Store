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
  String get errorOfflineLoginNotAvailable =>
      'يلزم تسجيل الدخول مع وجود إنترنت مرة واحدة على هذا الجهاز لتفعيل الدخول المحلي';

  @override
  String get errorUsernameLoginUnavailable =>
      'خدمة تسجيل الدخول باسم المستخدم غير متاحة حاليًا، استخدم البريد الإلكتروني أو راجع الإدارة';

  @override
  String get authErrorMissingCredentials =>
      'أدخل اسم المستخدم أو البريد الإلكتروني وكلمة المرور للمتابعة';

  @override
  String get authErrorInvalidCredentials =>
      'اسم المستخدم أو البريد الإلكتروني أو كلمة المرور غير صحيحة';

  @override
  String get authErrorEmployeeNotLinked =>
      'هذا الحساب غير مرتبط بموظف نشط، يرجى مراجعة الإدارة';

  @override
  String get authErrorOfflineLoginNotAvailable =>
      'يلزم تسجيل الدخول مع وجود إنترنت مرة واحدة على هذا الجهاز لتفعيل الدخول المحلي';

  @override
  String authErrorLocked(int seconds) {
    return 'تم إيقاف المحاولة مؤقتًا بعد عدة محاولات خاطئة، حاول بعد $seconds ثانية';
  }

  @override
  String get authErrorUsernameServiceUnavailable =>
      'خدمة الدخول باسم المستخدم غير متاحة حاليًا، جرّب البريد الإلكتروني أو راجع الإدارة';

  @override
  String get authErrorServerEndpointInvalid =>
      'رابط الخادم أو مسار خدمة تسجيل الدخول غير صحيح، يرجى مراجعة إعدادات الاتصال';

  @override
  String get authErrorAccessDenied =>
      'هذا الحساب غير مصرح له بالدخول، يرجى مراجعة الإدارة';

  @override
  String get authErrorDeviceRevoked =>
      'تم إيقاف هذا الجهاز عن الدخول والمزامنة، يرجى مراجعة الإدارة';

  @override
  String get authErrorServiceNotConfigured =>
      'خدمة تسجيل الدخول السحابي غير مهيأة في هذا الإصدار';

  @override
  String get authErrorNoInternet =>
      'لا يوجد اتصال بالإنترنت لإتمام تسجيل الدخول';

  @override
  String get authErrorTimeout =>
      'انتهت مهلة الاتصال أثناء تسجيل الدخول، حاول مرة أخرى';

  @override
  String get authErrorServerUnavailable =>
      'خدمة تسجيل الدخول غير متاحة مؤقتًا، حاول مرة أخرى لاحقًا';

  @override
  String get authErrorSignInFailed => 'تعذر إتمام تسجيل الدخول، حاول مرة أخرى';

  @override
  String get settingsSyncErrorNotConfigured =>
      'المزامنة السحابية غير مهيأة في هذا الإصدار';

  @override
  String get settingsSyncErrorDeviceRevoked =>
      'تم إيقاف هذا الجهاز عن المزامنة، يرجى مراجعة الإدارة';

  @override
  String get settingsSyncErrorDeviceNameRequired =>
      'أدخل اسم الجهاز قبل التسجيل';

  @override
  String get settingsSyncErrorDeviceNotProvisioned =>
      'يرجى تسجيل هذا الجهاز أولًا قبل بدء المزامنة';

  @override
  String get settingsSyncErrorNoInternet =>
      'لا يوجد اتصال بالإنترنت لإتمام المزامنة';

  @override
  String get settingsSyncErrorTimeout =>
      'انتهت مهلة الاتصال أثناء المزامنة، حاول مرة أخرى';

  @override
  String get settingsSyncErrorSessionExpired =>
      'انتهت جلسة السحابة، أعد تسجيل الدخول للمزامنة';

  @override
  String get settingsSyncErrorForbidden =>
      'ليست لديك صلاحية لتسجيل الجهاز أو تنفيذ هذه المزامنة';

  @override
  String get settingsSyncErrorEndpointInvalid =>
      'رابط الخادم أو خدمة المزامنة غير صحيحة، يرجى مراجعة إعدادات الاتصال';

  @override
  String get settingsSyncErrorConflict =>
      'تعذر إتمام المزامنة لوجود تعارض مع بيانات أخرى';

  @override
  String get settingsSyncErrorServerUnavailable =>
      'خدمة المزامنة غير متاحة مؤقتًا، حاول مرة أخرى لاحقًا';

  @override
  String get settingsSyncErrorStorageFull =>
      'مساحة التخزين ممتلئة ولا يمكن حفظ بيانات المزامنة';

  @override
  String get settingsSyncErrorLocalDbCorrupt =>
      'تعذر قراءة قاعدة البيانات المحلية أثناء المزامنة';

  @override
  String get settingsSyncErrorLocalStorageIo =>
      'حدث خطأ أثناء حفظ البيانات محليًا';

  @override
  String get settingsSyncErrorLocalConstraint =>
      'تعذر حفظ البيانات محليًا بسبب تعارض في القيود';

  @override
  String get settingsSyncErrorFailed => 'تعذر إتمام المزامنة، حاول مرة أخرى';

  @override
  String errorAuthLocked(int seconds) {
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
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get usernameLabel => 'اسم المستخدم';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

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
      'جلسة السحابة غير نشطة — يمكنك العمل محليًا، وأعد تسجيل الدخول بكلمة المرور للمزامنة';

  @override
  String get syncUnlockedOffline => 'وضع محلي (غير متصل بالسحابة)';

  @override
  String get syncRegisteredSuccess => 'تم تسجيل الجهاز بنجاح';

  @override
  String get catalogSignInTitle => 'سجّل الدخول لعرض الكتالوج';

  @override
  String get catalogSignInMessage =>
      'يعرض هذا القسم المنتجات المحفوظة في قاعدة البيانات المحلية للفرع النشط.';

  @override
  String get catalogEmptyTitle => 'لا توجد منتجات بعد';

  @override
  String get catalogEmptyMessage =>
      'يمكنك إضافة بيانات بداية تجريبية محليًا ثم مزامنتها مع السحابة من شاشة الإعدادات.';

  @override
  String get catalogSeedStarterAction => 'إضافة بيانات بداية';

  @override
  String catalogSeededMessage(int count) {
    return 'تمت إضافة $count قطعة محليًا. يمكنك الآن الضغط على مزامنة الآن لرفعها.';
  }

  @override
  String catalogAvailableCount(int count) {
    return 'المتاح: $count';
  }

  @override
  String get catalogLowStock => 'مخزون منخفض';

  @override
  String get catalogUnitCodesTitle => 'القطع المتوفرة (الباركود)';

  @override
  String get catalogNoUnits => 'لا توجد قطع مسجلة لهذا الصنف في الفرع النشط.';

  @override
  String get catalogUnitAvailable => 'متاح';

  @override
  String get catalogUnitSold => 'مباع';

  @override
  String get catalogUnitRetired => 'مستبعد';

  @override
  String get catalogUnitLost => 'مفقود';

  @override
  String get catalogUnitDamaged => 'تالف';

  @override
  String get catalogUnitRented => 'مؤجر';

  @override
  String get catalogCheckOtherBranches => 'فحص الفروع الأخرى';

  @override
  String get catalogCheckingOtherBranches => 'جارٍ الفحص...';

  @override
  String get catalogNoOtherBranches => 'لا توجد فروع أخرى نشطة لعرضها.';

  @override
  String get catalogErrorOtherBranchesOffline =>
      'تعذر فحص الفروع الأخرى حاليًا. تحقق من الاتصال بالإنترنت.';

  @override
  String get mediaCropTitle => 'قص الصورة وتأكيدها';

  @override
  String get mediaCropConfirm => 'قص وتأكيد';

  @override
  String get mediaCropFailed => 'تعذر قص الصورة، حاول مرة أخرى.';

  @override
  String get mediaPickFailed => 'تعذر قراءة أو حفظ الصورة، حاول مرة أخرى.';

  @override
  String get mediaChooseSourceTitle => 'اختر مصدر الصورة';

  @override
  String get mediaCameraOption => 'التقاط بالكاميرا';

  @override
  String get mediaGalleryOption => 'اختيار من الجهاز';

  @override
  String get invAddCategory => 'إضافة قسم';

  @override
  String get invAddProduct => 'إضافة منتج';

  @override
  String get invAddVariant => 'إضافة مقاس/لون';

  @override
  String get invEditProduct => 'تعديل المنتج';

  @override
  String get invArchive => 'أرشفة';

  @override
  String get invArchiveConfirmTitle => 'أرشفة الصنف؟';

  @override
  String get invArchiveConfirmMessage =>
      'سيتم إخفاء هذا الصنف من الكتالوج مع الاحتفاظ بسجله السابق.';

  @override
  String get invNameAr => 'الاسم بالعربية';

  @override
  String get invNameEn => 'الاسم بالإنجليزية';

  @override
  String get invCodePrefix => 'بادئة الكود (مثال: SUIT)';

  @override
  String get invProductName => 'اسم المنتج';

  @override
  String get invBrand => 'الماركة (اختياري)';

  @override
  String get invPurchasePrice => 'سعر الشراء (جنيه)';

  @override
  String get invSalePrice => 'سعر البيع (جنيه)';

  @override
  String get invWholesalePrice => 'سعر الجملة (اختياري)';

  @override
  String get invIsRentable => 'متاح للإيجار';

  @override
  String get invRentalPrice => 'سعر الإيجار (جنيه)';

  @override
  String get invDeposit => 'التأمين الافتراضي (جنيه)';

  @override
  String get invSku => 'كود الصنف SKU (اختياري)';

  @override
  String get invLowStockThreshold => 'حد التنبيه للمخزون المنخفض';

  @override
  String get invSearchOrAddColor => 'ابحث عن لون أو أضف جديد';

  @override
  String invAddNewColor(String name) {
    return 'إضافة اللون \"$name\"';
  }

  @override
  String get invColorCodeOptional => 'رمز اللون للباركود (اختياري، مثال: BK)';

  @override
  String get invPhotoButton => 'صورة';

  @override
  String get invPhotoSaved => 'تم حفظ الصورة وإضافتها لقائمة الرفع للسحابة.';

  @override
  String get invUnitsButton => 'القطع';

  @override
  String get invAddAutoUnits => 'توليد باركود تلقائي';

  @override
  String get invAutoCountLabel => 'عدد القطع';

  @override
  String get invManualBarcodeLabel => 'باركود يدوي / قارئ (اختياري)';

  @override
  String get invAddUnitsAction => 'إضافة القطع';

  @override
  String invUnitsAddedMessage(int count) {
    return 'تمت إضافة $count قطعة بنجاح.';
  }

  @override
  String get invChangeStatus => 'تغيير الحالة';

  @override
  String get invHistoryTitle => 'سجل الحركات';

  @override
  String get invNoMovements => 'لا توجد حركات مسجلة لهذه القطعة.';

  @override
  String get invSave => 'حفظ';

  @override
  String get invEdit => 'تعديل';

  @override
  String get catalogAllSizes => 'كل المقاسات';

  @override
  String get catalogRentableOnly => 'إيجار فقط';

  @override
  String get catalogColors => 'الألوان';

  @override
  String get catalogRetry => 'إعادة المحاولة';

  @override
  String catalogErrorDuplicateColor(String name) {
    return 'اللون $name موجود بالفعل في الكتالوج.';
  }

  @override
  String catalogErrorDuplicateBarcode(String barcode) {
    return 'الباركود $barcode مستخدم بالفعل لقطعة أخرى.';
  }

  @override
  String get catalogErrorDeviceNotProvisioned =>
      'يرجى تسجيل الجهاز من الإعدادات أولًا قبل إنشاء باركودات أو بيانات بداية.';

  @override
  String get catalogErrorNotFound => 'تعذر العثور على الصنف المطلوب.';

  @override
  String get catalogErrorRequiredField => 'يرجى إكمال الحقول المطلوبة.';

  @override
  String get catalogErrorStorageFull =>
      'مساحة التخزين ممتلئة ولا يمكن حفظ بيانات الكتالوج.';

  @override
  String get catalogErrorDatabase =>
      'تعذر قراءة أو حفظ بيانات الكتالوج محليًا.';

  @override
  String get catalogErrorGeneric =>
      'تعذر تحميل بيانات الكتالوج، حاول مرة أخرى.';
}
