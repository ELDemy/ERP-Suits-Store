// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Five Star ERP';

  @override
  String get loading => 'Loading';

  @override
  String get home => 'Home';

  @override
  String get appointments => 'Appointments';

  @override
  String get cashier => 'Cashier';

  @override
  String get more => 'More';

  @override
  String get products => 'Products';

  @override
  String get storeManagement => 'Store management';

  @override
  String get customers => 'Customers';

  @override
  String get inventory => 'Inventory';

  @override
  String get preparation => 'Preparation';

  @override
  String get purchasing => 'Purchasing';

  @override
  String get finance => 'Finance';

  @override
  String get administration => 'Administration';

  @override
  String get reports => 'Reports';

  @override
  String get settings => 'Settings';

  @override
  String get branch => 'Main branch';

  @override
  String get demo => 'Preview · fictional data';

  @override
  String get language => 'Language';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get toggleSidebar => 'Toggle sidebar';

  @override
  String get searchProducts => 'Search by name or code';

  @override
  String get productFilters => 'Filter products';

  @override
  String get categories => 'Categories';

  @override
  String get sizes => 'Sizes';

  @override
  String get applyFilters => 'Apply';

  @override
  String get cancel => 'Cancel';

  @override
  String get reset => 'Reset';

  @override
  String filterCount(String count) {
    return '$count filters selected';
  }

  @override
  String get category => 'Category';

  @override
  String get size => 'Size';

  @override
  String get color => 'Color';

  @override
  String get code => 'Code';

  @override
  String get suits => 'Suits';

  @override
  String get shirts => 'Shirts';

  @override
  String get shoes => 'Shoes';

  @override
  String get accessories => 'Accessories';

  @override
  String get oneSize => 'One size';

  @override
  String get salePrice => 'Sale price';

  @override
  String get rentalPrice => 'Rental price';

  @override
  String get rent => 'Rental';

  @override
  String get currency => 'EGP';

  @override
  String get noProducts => 'No products match your search';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get productDetails => 'Product details';

  @override
  String get backToProducts => 'Back to products';

  @override
  String get bookingCalendar => 'Booking calendar';

  @override
  String get fittings => 'Fittings';

  @override
  String get deliveries => 'Deliveries to customers';

  @override
  String get returns => 'Returns from customers';

  @override
  String get laundry => 'Laundry';

  @override
  String get tailoring => 'Tailoring';

  @override
  String get send => 'Send';

  @override
  String get receive => 'Receive';

  @override
  String get noAppointments => 'No appointments';

  @override
  String get scheduled => 'Scheduled';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get readyDelivery => 'Ready for delivery';

  @override
  String get awaitingReceipt => 'Waiting for receipt';

  @override
  String get readyReceipt => 'Ready for pickup';

  @override
  String get inProgress => 'In progress';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get pickProducts => 'Choose products';

  @override
  String get backToCashier => 'Back to Cashier';

  @override
  String get addToCashier => 'Add to Cashier';

  @override
  String get emptyCart => 'The cart is empty';

  @override
  String get remove => 'Remove';

  @override
  String get total => 'Total';

  @override
  String get missingPage => 'This page is unavailable';

  @override
  String get backHome => 'Back to Home';

  @override
  String get selectProduct => 'Select product';

  @override
  String get selected => 'Selected';

  @override
  String get appointmentTime => 'Time';

  @override
  String productCount(String count) {
    return '$count products';
  }

  @override
  String selectedCount(String count) {
    return '$count selected';
  }

  @override
  String get displayDensity => 'Display density';

  @override
  String get densityCompact => 'Compact';

  @override
  String get densityComfortable => 'Comfortable';

  @override
  String get densitySpacious => 'Spacious';

  @override
  String get componentPlayground => 'Component playground';

  @override
  String get playgroundBrand => 'Brand';

  @override
  String get playgroundActions => 'Actions and statuses';

  @override
  String get playgroundPrimary => 'Primary action';

  @override
  String get playgroundSecondary => 'Secondary action';

  @override
  String get playgroundDestructive => 'Sample delete';

  @override
  String get playgroundLoading => 'Toggle loading';

  @override
  String get playgroundDisabled => 'Disabled';

  @override
  String get statusError => 'Needs review';

  @override
  String get playgroundFields => 'Fields';

  @override
  String get playgroundCustomerName => 'Customer name';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get playgroundPhone => 'Phone number';

  @override
  String get invalidPhoneNumber =>
      'Phone number must start with 01 and be 11 digits';

  @override
  String get playgroundAmount => 'Amount';

  @override
  String get playgroundQuantity => 'Quantity';

  @override
  String get decreaseQuantity => 'Decrease quantity';

  @override
  String get increaseQuantity => 'Increase quantity';

  @override
  String get playgroundSubmit => 'Test submit';

  @override
  String playgroundSubmitted(String amount) {
    return 'Saved sample: $amount';
  }

  @override
  String get playgroundOverlays => 'Overlays and states';

  @override
  String get playgroundConfirm => 'Confirm dialog';

  @override
  String get playgroundDialogMessage =>
      'Press Esc to dismiss without confirming.';

  @override
  String get playgroundOpenSheet => 'Open side panel / sheet';

  @override
  String get playgroundSheetBody =>
      'Shows as a side panel on wide screens and a bottom sheet on compact screens.';

  @override
  String get close => 'Close';

  @override
  String get retry => 'Retry';

  @override
  String get playgroundEmptyTitle => 'No records yet';

  @override
  String get playgroundEmptyMessage => 'This is a sample empty state.';

  @override
  String get playgroundErrorTitle => 'Could not load data';

  @override
  String get playgroundErrorMessage =>
      'This is a sample error state with retry.';

  @override
  String get playgroundReferenceList => 'Appointments reference';

  @override
  String get errorGeneric => 'Something went wrong, please try again';

  @override
  String get errorNotFound => 'The requested item was not found';

  @override
  String errorDuplicateBarcode(String barcode) {
    return 'Barcode $barcode is already in use';
  }

  @override
  String errorRentalOverlap(String from, String to) {
    return 'This item is already reserved from $from to $to';
  }

  @override
  String errorHandoverGate(String balance) {
    return 'Cannot hand over before paying the remaining $balance EGP and deposit';
  }

  @override
  String get errorInvalidState =>
      'This action cannot be performed in the current state';

  @override
  String get errorNoInternet => 'No internet connection';

  @override
  String get errorTimeout => 'Connection timed out, please try again';

  @override
  String get errorUnauthorized => 'Please sign in to continue';

  @override
  String get errorForbidden => 'You do not have permission for this action';

  @override
  String get errorConflict =>
      'This conflicts with existing data, please review';

  @override
  String get errorInvalidAmount => 'Invalid amount';

  @override
  String get errorInvalidDiscount => 'Invalid discount';

  @override
  String get errorInvalidInput => 'Invalid input';

  @override
  String get errorMedia => 'Could not read or save the file';

  @override
  String get errorDatabaseConstraint => 'Local data constraint conflict';

  @override
  String get errorDatabaseFull => 'Device storage is full';

  @override
  String get errorDatabaseCorrupt => 'Local database could not be read';

  @override
  String get errorDatabaseIo => 'Local storage write error';

  @override
  String get errorSyncNotProvisioned =>
      'Device is not provisioned yet for invoices or barcodes';

  @override
  String get errorDeviceRevoked =>
      'This device has been revoked from syncing; please contact the administrator';

  @override
  String get errorInvalidCredentials => 'Invalid sign-in credentials';

  @override
  String get errorEmployeeNotLinked =>
      'This account is not linked to an active employee';

  @override
  String get errorOfflineLoginNotAvailable =>
      'Sign in online once on this device to enable offline sign-in';

  @override
  String get errorUsernameLoginUnavailable =>
      'Username sign-in service is unavailable right now. Please use email sign-in or contact the administrator.';

  @override
  String get authErrorMissingCredentials =>
      'Enter your username or email and password to continue.';

  @override
  String get authErrorInvalidCredentials =>
      'Incorrect username, email, or password.';

  @override
  String get authErrorEmployeeNotLinked =>
      'This account is not linked to an active employee. Please contact the administrator.';

  @override
  String get authErrorOfflineLoginNotAvailable =>
      'Sign in online once on this device to enable offline sign-in.';

  @override
  String authErrorLocked(int seconds) {
    return 'Too many failed attempts. Try again in ${seconds}s.';
  }

  @override
  String get authErrorUsernameServiceUnavailable =>
      'Username sign-in service is unavailable right now. Try email sign-in or contact the administrator.';

  @override
  String get authErrorServerEndpointInvalid =>
      'The server URL or sign-in endpoint is invalid. Please check your connection settings.';

  @override
  String get authErrorAccessDenied =>
      'This account is not authorized to sign in. Please contact the administrator.';

  @override
  String get authErrorDeviceRevoked =>
      'This device has been revoked from signing in and syncing. Please contact the administrator.';

  @override
  String get authErrorServiceNotConfigured =>
      'Cloud sign-in is not configured in this build.';

  @override
  String get authErrorNoInternet =>
      'No internet connection to complete sign-in.';

  @override
  String get authErrorTimeout => 'Sign-in timed out. Please try again.';

  @override
  String get authErrorServerUnavailable =>
      'The sign-in service is temporarily unavailable. Please try again later.';

  @override
  String get authErrorSignInFailed =>
      'Could not complete sign-in. Please try again.';

  @override
  String get settingsSyncErrorNotConfigured =>
      'Cloud sync is not configured in this build.';

  @override
  String get settingsSyncErrorDeviceRevoked =>
      'This device has been revoked from syncing. Please contact the administrator.';

  @override
  String get settingsSyncErrorDeviceNameRequired =>
      'Enter a device name before registering.';

  @override
  String get settingsSyncErrorDeviceNotProvisioned =>
      'Register this device first before syncing.';

  @override
  String get settingsSyncErrorNoInternet =>
      'No internet connection to complete sync.';

  @override
  String get settingsSyncErrorTimeout => 'Sync timed out. Please try again.';

  @override
  String get settingsSyncErrorSessionExpired =>
      'Your cloud session expired. Sign in again to sync.';

  @override
  String get settingsSyncErrorForbidden =>
      'You do not have permission to register this device or run this sync.';

  @override
  String get settingsSyncErrorEndpointInvalid =>
      'The server URL or sync endpoint is invalid. Please check your connection settings.';

  @override
  String get settingsSyncErrorConflict =>
      'Sync could not finish because of a conflict with existing data.';

  @override
  String get settingsSyncErrorServerUnavailable =>
      'The sync service is temporarily unavailable. Please try again later.';

  @override
  String get settingsSyncErrorStorageFull =>
      'Device storage is full and sync data cannot be saved.';

  @override
  String get settingsSyncErrorLocalDbCorrupt =>
      'Could not read the local database during sync.';

  @override
  String get settingsSyncErrorLocalStorageIo =>
      'Could not write sync data to local storage.';

  @override
  String get settingsSyncErrorLocalConstraint =>
      'Could not save sync data locally due to a constraint conflict.';

  @override
  String get settingsSyncErrorFailed =>
      'Could not complete sync. Please try again.';

  @override
  String errorAuthLocked(int seconds) {
    return 'Too many attempts; try again in ${seconds}s';
  }

  @override
  String get errorSyncNotConfigured =>
      'Cloud sync is not configured in this build';

  @override
  String get signIn => 'Sign In';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signInAgain => 'Sign In Again';

  @override
  String get signInSubtitle => 'Choose a sign-in method to continue';

  @override
  String get authTabEmail => 'Email';

  @override
  String get authTabUsername => 'Username';

  @override
  String get emailLabel => 'Email';

  @override
  String get usernameLabel => 'Username';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get accountAndSync => 'Account & Sync';

  @override
  String get notSignedIn => 'Not signed in';

  @override
  String get deviceLabel => 'Device';

  @override
  String get deviceNameLabel => 'Device name';

  @override
  String deviceNumberValue(String number) {
    return 'Device #$number';
  }

  @override
  String get deviceNotRegistered => 'Device not registered yet';

  @override
  String get registerDevice => 'Register Device';

  @override
  String get syncNow => 'Sync Now';

  @override
  String get syncing => 'Syncing...';

  @override
  String lastSyncedAt(String time) {
    return 'Last synced: $time';
  }

  @override
  String get neverSynced => 'Never synced yet';

  @override
  String pendingChangesCount(int count) {
    return 'Pending changes: $count';
  }

  @override
  String failedChangesCount(int count) {
    return 'Failed changes: $count';
  }

  @override
  String pendingFilesCount(int count) {
    return 'Pending files: $count';
  }

  @override
  String syncSummary(int pushed, int pulled, int files) {
    return 'Pushed $pushed, pulled $pulled records, uploaded $files files';
  }

  @override
  String get syncNeedsReauth =>
      'Cloud session inactive — you can work locally; sign in with your password to sync';

  @override
  String get syncUnlockedOffline => 'Local mode (not connected to cloud)';

  @override
  String get syncRegisteredSuccess => 'Device registered successfully';

  @override
  String get catalogSignInTitle => 'Sign in to view catalog';

  @override
  String get catalogSignInMessage =>
      'This screen displays products stored in the local database for your active branch.';

  @override
  String get catalogEmptyTitle => 'No products yet';

  @override
  String get catalogEmptyMessage =>
      'Seed starter products locally, then push them to the cloud using Sync Now in Settings.';

  @override
  String get catalogSeedStarterAction => 'Seed starter catalog';

  @override
  String catalogSeededMessage(int count) {
    return 'Added $count units locally. Run Sync Now in Settings to upload them.';
  }

  @override
  String catalogAvailableCount(int count) {
    return 'Available: $count';
  }

  @override
  String get catalogLowStock => 'Low stock';

  @override
  String get catalogUnitCodesTitle => 'Physical units (barcodes)';

  @override
  String get catalogNoUnits =>
      'No units recorded for this variant in the active branch.';

  @override
  String get catalogUnitAvailable => 'Available';

  @override
  String get catalogUnitSold => 'Sold';

  @override
  String get catalogUnitRetired => 'Retired';

  @override
  String get catalogUnitLost => 'Lost';

  @override
  String get catalogUnitDamaged => 'Damaged';

  @override
  String get catalogUnitRented => 'Rented';

  @override
  String get catalogCheckOtherBranches => 'Check other branches';

  @override
  String get catalogCheckingOtherBranches => 'Checking...';

  @override
  String get catalogNoOtherBranches => 'No other active branches found.';

  @override
  String get catalogErrorOtherBranchesOffline =>
      'Could not check other branches right now. Check your internet connection.';

  @override
  String get mediaCropTitle => 'Crop and confirm photo';

  @override
  String get mediaCropConfirm => 'Crop & confirm';

  @override
  String get mediaCropFailed => 'Could not crop the image. Please try again.';

  @override
  String get mediaPickFailed =>
      'Could not read or save the image. Please try again.';

  @override
  String get mediaChooseSourceTitle => 'Choose photo source';

  @override
  String get mediaCameraOption => 'Take photo';

  @override
  String get mediaGalleryOption => 'Choose from device';

  @override
  String get invAddCategory => 'Add category';

  @override
  String get invAddProduct => 'Add product';

  @override
  String get invAddVariant => 'Add variant';

  @override
  String get invEditProduct => 'Edit product';

  @override
  String get invArchive => 'Archive';

  @override
  String get invArchiveConfirmTitle => 'Archive item?';

  @override
  String get invArchiveConfirmMessage =>
      'This hides the item from the catalog while preserving past history.';

  @override
  String get invNameAr => 'Arabic name';

  @override
  String get invNameEn => 'English name';

  @override
  String get invCodePrefix => 'Code prefix (e.g. SUIT)';

  @override
  String get invProductName => 'Product name';

  @override
  String get invBrand => 'Brand (optional)';

  @override
  String get invPurchasePrice => 'Purchase price (EGP)';

  @override
  String get invSalePrice => 'Sale price (EGP)';

  @override
  String get invWholesalePrice => 'Wholesale price (optional)';

  @override
  String get invIsRentable => 'Available for rent';

  @override
  String get invRentalPrice => 'Rental price (EGP)';

  @override
  String get invDeposit => 'Default deposit (EGP)';

  @override
  String get invSku => 'SKU code (optional)';

  @override
  String get invLowStockThreshold => 'Low-stock threshold';

  @override
  String get invSearchOrAddColor => 'Search or add color';

  @override
  String invAddNewColor(String name) {
    return 'Add color \"$name\"';
  }

  @override
  String get invColorCodeOptional => 'Barcode color code (optional, e.g. BK)';

  @override
  String get invPhotoButton => 'Photo';

  @override
  String get invPhotoSaved => 'Photo saved and queued for cloud upload.';

  @override
  String get invUnitsButton => 'Units';

  @override
  String get invAddAutoUnits => 'Auto-generate barcodes';

  @override
  String get invAutoCountLabel => 'Unit count';

  @override
  String get invManualBarcodeLabel => 'Manual / scanner barcode (optional)';

  @override
  String get invAddUnitsAction => 'Add units';

  @override
  String invUnitsAddedMessage(int count) {
    return 'Added $count units.';
  }

  @override
  String get invChangeStatus => 'Change status';

  @override
  String get invHistoryTitle => 'Movement history';

  @override
  String get invNoMovements => 'No movements recorded for this unit.';

  @override
  String get invSave => 'Save';

  @override
  String get invEdit => 'Edit';

  @override
  String get catalogAllSizes => 'All sizes';

  @override
  String get catalogRentableOnly => 'Rentable only';

  @override
  String get catalogColors => 'Colors';

  @override
  String get catalogRetry => 'Retry';

  @override
  String catalogErrorDuplicateColor(String name) {
    return 'Color $name already exists in the catalog.';
  }

  @override
  String catalogErrorDuplicateBarcode(String barcode) {
    return 'Barcode $barcode is already assigned to another unit.';
  }

  @override
  String get catalogErrorDeviceNotProvisioned =>
      'Register this device in Settings first before generating barcodes or seeding starter products.';

  @override
  String get catalogErrorNotFound =>
      'The requested catalog item was not found.';

  @override
  String get catalogErrorRequiredField =>
      'Please complete the required fields.';

  @override
  String get catalogErrorStorageFull =>
      'Device storage is full and catalog changes cannot be saved.';

  @override
  String get catalogErrorDatabase =>
      'Could not read or save catalog data locally.';

  @override
  String get catalogErrorGeneric =>
      'Could not load catalog data. Please try again.';
}
