import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Five Star ERP'**
  String get appTitle;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @appointments.
  ///
  /// In en, this message translates to:
  /// **'Appointments'**
  String get appointments;

  /// No description provided for @cashier.
  ///
  /// In en, this message translates to:
  /// **'Cashier'**
  String get cashier;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// No description provided for @products.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get products;

  /// No description provided for @storeManagement.
  ///
  /// In en, this message translates to:
  /// **'Store management'**
  String get storeManagement;

  /// No description provided for @customers.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customers;

  /// No description provided for @inventory.
  ///
  /// In en, this message translates to:
  /// **'Inventory'**
  String get inventory;

  /// No description provided for @preparation.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get preparation;

  /// No description provided for @purchasing.
  ///
  /// In en, this message translates to:
  /// **'Purchasing'**
  String get purchasing;

  /// No description provided for @finance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get finance;

  /// No description provided for @administration.
  ///
  /// In en, this message translates to:
  /// **'Administration'**
  String get administration;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @branch.
  ///
  /// In en, this message translates to:
  /// **'Main branch'**
  String get branch;

  /// No description provided for @demo.
  ///
  /// In en, this message translates to:
  /// **'Preview · fictional data'**
  String get demo;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageArabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get languageArabic;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @toggleSidebar.
  ///
  /// In en, this message translates to:
  /// **'Toggle sidebar'**
  String get toggleSidebar;

  /// No description provided for @searchProducts.
  ///
  /// In en, this message translates to:
  /// **'Search by name or code'**
  String get searchProducts;

  /// No description provided for @productFilters.
  ///
  /// In en, this message translates to:
  /// **'Filter products'**
  String get productFilters;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @sizes.
  ///
  /// In en, this message translates to:
  /// **'Sizes'**
  String get sizes;

  /// No description provided for @applyFilters.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyFilters;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @filterCount.
  ///
  /// In en, this message translates to:
  /// **'{count} filters selected'**
  String filterCount(String count);

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @size.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get size;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @suits.
  ///
  /// In en, this message translates to:
  /// **'Suits'**
  String get suits;

  /// No description provided for @shirts.
  ///
  /// In en, this message translates to:
  /// **'Shirts'**
  String get shirts;

  /// No description provided for @shoes.
  ///
  /// In en, this message translates to:
  /// **'Shoes'**
  String get shoes;

  /// No description provided for @accessories.
  ///
  /// In en, this message translates to:
  /// **'Accessories'**
  String get accessories;

  /// No description provided for @oneSize.
  ///
  /// In en, this message translates to:
  /// **'One size'**
  String get oneSize;

  /// No description provided for @salePrice.
  ///
  /// In en, this message translates to:
  /// **'Sale price'**
  String get salePrice;

  /// No description provided for @rentalPrice.
  ///
  /// In en, this message translates to:
  /// **'Rental price'**
  String get rentalPrice;

  /// No description provided for @rent.
  ///
  /// In en, this message translates to:
  /// **'Rental'**
  String get rent;

  /// No description provided for @currency.
  ///
  /// In en, this message translates to:
  /// **'EGP'**
  String get currency;

  /// No description provided for @noProducts.
  ///
  /// In en, this message translates to:
  /// **'No products match your search'**
  String get noProducts;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @productDetails.
  ///
  /// In en, this message translates to:
  /// **'Product details'**
  String get productDetails;

  /// No description provided for @backToProducts.
  ///
  /// In en, this message translates to:
  /// **'Back to products'**
  String get backToProducts;

  /// No description provided for @bookingCalendar.
  ///
  /// In en, this message translates to:
  /// **'Booking calendar'**
  String get bookingCalendar;

  /// No description provided for @fittings.
  ///
  /// In en, this message translates to:
  /// **'Fittings'**
  String get fittings;

  /// No description provided for @deliveries.
  ///
  /// In en, this message translates to:
  /// **'Deliveries to customers'**
  String get deliveries;

  /// No description provided for @returns.
  ///
  /// In en, this message translates to:
  /// **'Returns from customers'**
  String get returns;

  /// No description provided for @laundry.
  ///
  /// In en, this message translates to:
  /// **'Laundry'**
  String get laundry;

  /// No description provided for @tailoring.
  ///
  /// In en, this message translates to:
  /// **'Tailoring'**
  String get tailoring;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @receive.
  ///
  /// In en, this message translates to:
  /// **'Receive'**
  String get receive;

  /// No description provided for @noAppointments.
  ///
  /// In en, this message translates to:
  /// **'No appointments'**
  String get noAppointments;

  /// No description provided for @scheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get scheduled;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// No description provided for @readyDelivery.
  ///
  /// In en, this message translates to:
  /// **'Ready for delivery'**
  String get readyDelivery;

  /// No description provided for @awaitingReceipt.
  ///
  /// In en, this message translates to:
  /// **'Waiting for receipt'**
  String get awaitingReceipt;

  /// No description provided for @readyReceipt.
  ///
  /// In en, this message translates to:
  /// **'Ready for pickup'**
  String get readyReceipt;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgress;

  /// No description provided for @previousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get nextDay;

  /// No description provided for @pickProducts.
  ///
  /// In en, this message translates to:
  /// **'Choose products'**
  String get pickProducts;

  /// No description provided for @backToCashier.
  ///
  /// In en, this message translates to:
  /// **'Back to Cashier'**
  String get backToCashier;

  /// No description provided for @addToCashier.
  ///
  /// In en, this message translates to:
  /// **'Add to Cashier'**
  String get addToCashier;

  /// No description provided for @emptyCart.
  ///
  /// In en, this message translates to:
  /// **'The cart is empty'**
  String get emptyCart;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @missingPage.
  ///
  /// In en, this message translates to:
  /// **'This page is unavailable'**
  String get missingPage;

  /// No description provided for @backHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get backHome;

  /// No description provided for @selectProduct.
  ///
  /// In en, this message translates to:
  /// **'Select product'**
  String get selectProduct;

  /// No description provided for @selected.
  ///
  /// In en, this message translates to:
  /// **'Selected'**
  String get selected;

  /// No description provided for @appointmentTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get appointmentTime;

  /// No description provided for @productCount.
  ///
  /// In en, this message translates to:
  /// **'{count} products'**
  String productCount(String count);

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(String count);

  /// No description provided for @displayDensity.
  ///
  /// In en, this message translates to:
  /// **'Display density'**
  String get displayDensity;

  /// No description provided for @densityCompact.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get densityCompact;

  /// No description provided for @densityComfortable.
  ///
  /// In en, this message translates to:
  /// **'Comfortable'**
  String get densityComfortable;

  /// No description provided for @densitySpacious.
  ///
  /// In en, this message translates to:
  /// **'Spacious'**
  String get densitySpacious;

  /// No description provided for @componentPlayground.
  ///
  /// In en, this message translates to:
  /// **'Component playground'**
  String get componentPlayground;

  /// No description provided for @playgroundBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand'**
  String get playgroundBrand;

  /// No description provided for @playgroundActions.
  ///
  /// In en, this message translates to:
  /// **'Actions and statuses'**
  String get playgroundActions;

  /// No description provided for @playgroundPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary action'**
  String get playgroundPrimary;

  /// No description provided for @playgroundSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary action'**
  String get playgroundSecondary;

  /// No description provided for @playgroundDestructive.
  ///
  /// In en, this message translates to:
  /// **'Sample delete'**
  String get playgroundDestructive;

  /// No description provided for @playgroundLoading.
  ///
  /// In en, this message translates to:
  /// **'Toggle loading'**
  String get playgroundLoading;

  /// No description provided for @playgroundDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get playgroundDisabled;

  /// No description provided for @statusError.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get statusError;

  /// No description provided for @playgroundFields.
  ///
  /// In en, this message translates to:
  /// **'Fields'**
  String get playgroundFields;

  /// No description provided for @playgroundCustomerName.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get playgroundCustomerName;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get fieldRequired;

  /// No description provided for @playgroundPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get playgroundPhone;

  /// No description provided for @invalidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number must start with 01 and be 11 digits'**
  String get invalidPhoneNumber;

  /// No description provided for @playgroundAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get playgroundAmount;

  /// No description provided for @playgroundQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get playgroundQuantity;

  /// No description provided for @decreaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Decrease quantity'**
  String get decreaseQuantity;

  /// No description provided for @increaseQuantity.
  ///
  /// In en, this message translates to:
  /// **'Increase quantity'**
  String get increaseQuantity;

  /// No description provided for @playgroundSubmit.
  ///
  /// In en, this message translates to:
  /// **'Test submit'**
  String get playgroundSubmit;

  /// No description provided for @playgroundSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Saved sample: {amount}'**
  String playgroundSubmitted(String amount);

  /// No description provided for @playgroundOverlays.
  ///
  /// In en, this message translates to:
  /// **'Overlays and states'**
  String get playgroundOverlays;

  /// No description provided for @playgroundConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm dialog'**
  String get playgroundConfirm;

  /// No description provided for @playgroundDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'Press Esc to dismiss without confirming.'**
  String get playgroundDialogMessage;

  /// No description provided for @playgroundOpenSheet.
  ///
  /// In en, this message translates to:
  /// **'Open side panel / sheet'**
  String get playgroundOpenSheet;

  /// No description provided for @playgroundSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Shows as a side panel on wide screens and a bottom sheet on compact screens.'**
  String get playgroundSheetBody;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @playgroundEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No records yet'**
  String get playgroundEmptyTitle;

  /// No description provided for @playgroundEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'This is a sample empty state.'**
  String get playgroundEmptyMessage;

  /// No description provided for @playgroundErrorTitle.
  ///
  /// In en, this message translates to:
  /// **'Could not load data'**
  String get playgroundErrorTitle;

  /// No description provided for @playgroundErrorMessage.
  ///
  /// In en, this message translates to:
  /// **'This is a sample error state with retry.'**
  String get playgroundErrorMessage;

  /// No description provided for @playgroundReferenceList.
  ///
  /// In en, this message translates to:
  /// **'Appointments reference'**
  String get playgroundReferenceList;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong, please try again'**
  String get errorGeneric;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested item was not found'**
  String get errorNotFound;

  /// No description provided for @errorDuplicateBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode {barcode} is already in use'**
  String errorDuplicateBarcode(String barcode);

  /// No description provided for @errorRentalOverlap.
  ///
  /// In en, this message translates to:
  /// **'This item is already reserved from {from} to {to}'**
  String errorRentalOverlap(String from, String to);

  /// No description provided for @errorHandoverGate.
  ///
  /// In en, this message translates to:
  /// **'Cannot hand over before paying the remaining {balance} EGP and deposit'**
  String errorHandoverGate(String balance);

  /// No description provided for @errorInvalidState.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be performed in the current state'**
  String get errorInvalidState;

  /// No description provided for @errorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNoInternet;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Connection timed out, please try again'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Please sign in to continue'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission for this action'**
  String get errorForbidden;

  /// No description provided for @errorConflict.
  ///
  /// In en, this message translates to:
  /// **'This conflicts with existing data, please review'**
  String get errorConflict;

  /// No description provided for @errorInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'Invalid amount'**
  String get errorInvalidAmount;

  /// No description provided for @errorInvalidDiscount.
  ///
  /// In en, this message translates to:
  /// **'Invalid discount'**
  String get errorInvalidDiscount;

  /// No description provided for @errorInvalidInput.
  ///
  /// In en, this message translates to:
  /// **'Invalid input'**
  String get errorInvalidInput;

  /// No description provided for @errorMedia.
  ///
  /// In en, this message translates to:
  /// **'Could not read or save the file'**
  String get errorMedia;

  /// No description provided for @errorDatabaseConstraint.
  ///
  /// In en, this message translates to:
  /// **'Local data constraint conflict'**
  String get errorDatabaseConstraint;

  /// No description provided for @errorDatabaseFull.
  ///
  /// In en, this message translates to:
  /// **'Device storage is full'**
  String get errorDatabaseFull;

  /// No description provided for @errorDatabaseCorrupt.
  ///
  /// In en, this message translates to:
  /// **'Local database could not be read'**
  String get errorDatabaseCorrupt;

  /// No description provided for @errorDatabaseIo.
  ///
  /// In en, this message translates to:
  /// **'Local storage write error'**
  String get errorDatabaseIo;

  /// No description provided for @errorSyncNotProvisioned.
  ///
  /// In en, this message translates to:
  /// **'Device is not provisioned yet for invoices or barcodes'**
  String get errorSyncNotProvisioned;

  /// No description provided for @errorDeviceRevoked.
  ///
  /// In en, this message translates to:
  /// **'This device has been revoked from syncing; please contact the administrator'**
  String get errorDeviceRevoked;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid sign-in credentials'**
  String get errorInvalidCredentials;

  /// No description provided for @errorEmployeeNotLinked.
  ///
  /// In en, this message translates to:
  /// **'This account is not linked to an active employee'**
  String get errorEmployeeNotLinked;

  /// No description provided for @errorOfflineLoginNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Sign in online once on this device to enable offline sign-in'**
  String get errorOfflineLoginNotAvailable;

  /// No description provided for @errorUsernameLoginUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Username sign-in service is unavailable right now. Please use email sign-in or contact the administrator.'**
  String get errorUsernameLoginUnavailable;

  /// No description provided for @authErrorMissingCredentials.
  ///
  /// In en, this message translates to:
  /// **'Enter your username or email and password to continue.'**
  String get authErrorMissingCredentials;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect username, email, or password.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmployeeNotLinked.
  ///
  /// In en, this message translates to:
  /// **'This account is not linked to an active employee. Please contact the administrator.'**
  String get authErrorEmployeeNotLinked;

  /// No description provided for @authErrorOfflineLoginNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Sign in online once on this device to enable offline sign-in.'**
  String get authErrorOfflineLoginNotAvailable;

  /// No description provided for @authErrorLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many failed attempts. Try again in {seconds}s.'**
  String authErrorLocked(int seconds);

  /// No description provided for @authErrorUsernameServiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Username sign-in service is unavailable right now. Try email sign-in or contact the administrator.'**
  String get authErrorUsernameServiceUnavailable;

  /// No description provided for @authErrorServerEndpointInvalid.
  ///
  /// In en, this message translates to:
  /// **'The server URL or sign-in endpoint is invalid. Please check your connection settings.'**
  String get authErrorServerEndpointInvalid;

  /// No description provided for @authErrorAccessDenied.
  ///
  /// In en, this message translates to:
  /// **'This account is not authorized to sign in. Please contact the administrator.'**
  String get authErrorAccessDenied;

  /// No description provided for @authErrorDeviceRevoked.
  ///
  /// In en, this message translates to:
  /// **'This device has been revoked from signing in and syncing. Please contact the administrator.'**
  String get authErrorDeviceRevoked;

  /// No description provided for @authErrorServiceNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Cloud sign-in is not configured in this build.'**
  String get authErrorServiceNotConfigured;

  /// No description provided for @authErrorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection to complete sign-in.'**
  String get authErrorNoInternet;

  /// No description provided for @authErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Sign-in timed out. Please try again.'**
  String get authErrorTimeout;

  /// No description provided for @authErrorServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The sign-in service is temporarily unavailable. Please try again later.'**
  String get authErrorServerUnavailable;

  /// No description provided for @authErrorSignInFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete sign-in. Please try again.'**
  String get authErrorSignInFailed;

  /// No description provided for @settingsSyncErrorNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync is not configured in this build.'**
  String get settingsSyncErrorNotConfigured;

  /// No description provided for @settingsSyncErrorDeviceRevoked.
  ///
  /// In en, this message translates to:
  /// **'This device has been revoked from syncing. Please contact the administrator.'**
  String get settingsSyncErrorDeviceRevoked;

  /// No description provided for @settingsSyncErrorDeviceNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a device name before registering.'**
  String get settingsSyncErrorDeviceNameRequired;

  /// No description provided for @settingsSyncErrorDeviceNotProvisioned.
  ///
  /// In en, this message translates to:
  /// **'Register this device first before syncing.'**
  String get settingsSyncErrorDeviceNotProvisioned;

  /// No description provided for @settingsSyncErrorNoInternet.
  ///
  /// In en, this message translates to:
  /// **'No internet connection to complete sync.'**
  String get settingsSyncErrorNoInternet;

  /// No description provided for @settingsSyncErrorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Sync timed out. Please try again.'**
  String get settingsSyncErrorTimeout;

  /// No description provided for @settingsSyncErrorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your cloud session expired. Sign in again to sync.'**
  String get settingsSyncErrorSessionExpired;

  /// No description provided for @settingsSyncErrorForbidden.
  ///
  /// In en, this message translates to:
  /// **'You do not have permission to register this device or run this sync.'**
  String get settingsSyncErrorForbidden;

  /// No description provided for @settingsSyncErrorEndpointInvalid.
  ///
  /// In en, this message translates to:
  /// **'The server URL or sync endpoint is invalid. Please check your connection settings.'**
  String get settingsSyncErrorEndpointInvalid;

  /// No description provided for @settingsSyncErrorConflict.
  ///
  /// In en, this message translates to:
  /// **'Sync could not finish because of a conflict with existing data.'**
  String get settingsSyncErrorConflict;

  /// No description provided for @settingsSyncErrorServerUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The sync service is temporarily unavailable. Please try again later.'**
  String get settingsSyncErrorServerUnavailable;

  /// No description provided for @settingsSyncErrorStorageFull.
  ///
  /// In en, this message translates to:
  /// **'Device storage is full and sync data cannot be saved.'**
  String get settingsSyncErrorStorageFull;

  /// No description provided for @settingsSyncErrorLocalDbCorrupt.
  ///
  /// In en, this message translates to:
  /// **'Could not read the local database during sync.'**
  String get settingsSyncErrorLocalDbCorrupt;

  /// No description provided for @settingsSyncErrorLocalStorageIo.
  ///
  /// In en, this message translates to:
  /// **'Could not write sync data to local storage.'**
  String get settingsSyncErrorLocalStorageIo;

  /// No description provided for @settingsSyncErrorLocalConstraint.
  ///
  /// In en, this message translates to:
  /// **'Could not save sync data locally due to a constraint conflict.'**
  String get settingsSyncErrorLocalConstraint;

  /// No description provided for @settingsSyncErrorFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not complete sync. Please try again.'**
  String get settingsSyncErrorFailed;

  /// No description provided for @errorAuthLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts; try again in {seconds}s'**
  String errorAuthLocked(int seconds);

  /// No description provided for @errorSyncNotConfigured.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync is not configured in this build'**
  String get errorSyncNotConfigured;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @signInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign In Again'**
  String get signInAgain;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a sign-in method to continue'**
  String get signInSubtitle;

  /// No description provided for @authTabEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get authTabEmail;

  /// No description provided for @authTabUsername.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get authTabUsername;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @usernameLabel.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @accountAndSync.
  ///
  /// In en, this message translates to:
  /// **'Account & Sync'**
  String get accountAndSync;

  /// No description provided for @notSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Not signed in'**
  String get notSignedIn;

  /// No description provided for @deviceLabel.
  ///
  /// In en, this message translates to:
  /// **'Device'**
  String get deviceLabel;

  /// No description provided for @deviceNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Device name'**
  String get deviceNameLabel;

  /// No description provided for @deviceNumberValue.
  ///
  /// In en, this message translates to:
  /// **'Device #{number}'**
  String deviceNumberValue(String number);

  /// No description provided for @deviceNotRegistered.
  ///
  /// In en, this message translates to:
  /// **'Device not registered yet'**
  String get deviceNotRegistered;

  /// No description provided for @registerDevice.
  ///
  /// In en, this message translates to:
  /// **'Register Device'**
  String get registerDevice;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNow;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @lastSyncedAt.
  ///
  /// In en, this message translates to:
  /// **'Last synced: {time}'**
  String lastSyncedAt(String time);

  /// No description provided for @neverSynced.
  ///
  /// In en, this message translates to:
  /// **'Never synced yet'**
  String get neverSynced;

  /// No description provided for @pendingChangesCount.
  ///
  /// In en, this message translates to:
  /// **'Pending changes: {count}'**
  String pendingChangesCount(int count);

  /// No description provided for @failedChangesCount.
  ///
  /// In en, this message translates to:
  /// **'Failed changes: {count}'**
  String failedChangesCount(int count);

  /// No description provided for @pendingFilesCount.
  ///
  /// In en, this message translates to:
  /// **'Pending files: {count}'**
  String pendingFilesCount(int count);

  /// No description provided for @syncSummary.
  ///
  /// In en, this message translates to:
  /// **'Pushed {pushed}, pulled {pulled} records, uploaded {files} files'**
  String syncSummary(int pushed, int pulled, int files);

  /// No description provided for @syncNeedsReauth.
  ///
  /// In en, this message translates to:
  /// **'Cloud session inactive — you can work locally; sign in with your password to sync'**
  String get syncNeedsReauth;

  /// No description provided for @syncUnlockedOffline.
  ///
  /// In en, this message translates to:
  /// **'Local mode (not connected to cloud)'**
  String get syncUnlockedOffline;

  /// No description provided for @syncRegisteredSuccess.
  ///
  /// In en, this message translates to:
  /// **'Device registered successfully'**
  String get syncRegisteredSuccess;

  /// No description provided for @catalogSignInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to view catalog'**
  String get catalogSignInTitle;

  /// No description provided for @catalogSignInMessage.
  ///
  /// In en, this message translates to:
  /// **'This screen displays products stored in the local database for your active branch.'**
  String get catalogSignInMessage;

  /// No description provided for @catalogEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get catalogEmptyTitle;

  /// No description provided for @catalogEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Seed starter products locally, then push them to the cloud using Sync Now in Settings.'**
  String get catalogEmptyMessage;

  /// No description provided for @catalogSeedStarterAction.
  ///
  /// In en, this message translates to:
  /// **'Seed starter catalog'**
  String get catalogSeedStarterAction;

  /// No description provided for @catalogSeededMessage.
  ///
  /// In en, this message translates to:
  /// **'Added {count} units locally. Run Sync Now in Settings to upload them.'**
  String catalogSeededMessage(int count);

  /// No description provided for @catalogAvailableCount.
  ///
  /// In en, this message translates to:
  /// **'Available: {count}'**
  String catalogAvailableCount(int count);

  /// No description provided for @catalogLowStock.
  ///
  /// In en, this message translates to:
  /// **'Low stock'**
  String get catalogLowStock;

  /// No description provided for @catalogUnitCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Physical units (barcodes)'**
  String get catalogUnitCodesTitle;

  /// No description provided for @catalogNoUnits.
  ///
  /// In en, this message translates to:
  /// **'No units recorded for this variant in the active branch.'**
  String get catalogNoUnits;

  /// No description provided for @catalogUnitAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get catalogUnitAvailable;

  /// No description provided for @catalogUnitSold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get catalogUnitSold;

  /// No description provided for @catalogUnitRetired.
  ///
  /// In en, this message translates to:
  /// **'Retired'**
  String get catalogUnitRetired;

  /// No description provided for @catalogUnitLost.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get catalogUnitLost;

  /// No description provided for @catalogUnitDamaged.
  ///
  /// In en, this message translates to:
  /// **'Damaged'**
  String get catalogUnitDamaged;

  /// No description provided for @catalogUnitRented.
  ///
  /// In en, this message translates to:
  /// **'Rented'**
  String get catalogUnitRented;

  /// No description provided for @catalogCheckOtherBranches.
  ///
  /// In en, this message translates to:
  /// **'Check other branches'**
  String get catalogCheckOtherBranches;

  /// No description provided for @catalogCheckingOtherBranches.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get catalogCheckingOtherBranches;

  /// No description provided for @catalogNoOtherBranches.
  ///
  /// In en, this message translates to:
  /// **'No other active branches found.'**
  String get catalogNoOtherBranches;

  /// No description provided for @catalogErrorOtherBranchesOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not check other branches right now. Check your internet connection.'**
  String get catalogErrorOtherBranchesOffline;

  /// No description provided for @mediaCropTitle.
  ///
  /// In en, this message translates to:
  /// **'Crop and confirm photo'**
  String get mediaCropTitle;

  /// No description provided for @mediaCropConfirm.
  ///
  /// In en, this message translates to:
  /// **'Crop & confirm'**
  String get mediaCropConfirm;

  /// No description provided for @mediaCropFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not crop the image. Please try again.'**
  String get mediaCropFailed;

  /// No description provided for @mediaPickFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read or save the image. Please try again.'**
  String get mediaPickFailed;

  /// No description provided for @mediaChooseSourceTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose photo source'**
  String get mediaChooseSourceTitle;

  /// No description provided for @mediaCameraOption.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get mediaCameraOption;

  /// No description provided for @mediaGalleryOption.
  ///
  /// In en, this message translates to:
  /// **'Choose from device'**
  String get mediaGalleryOption;

  /// No description provided for @invAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get invAddCategory;

  /// No description provided for @invAddProduct.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get invAddProduct;

  /// No description provided for @invAddVariant.
  ///
  /// In en, this message translates to:
  /// **'Add variant'**
  String get invAddVariant;

  /// No description provided for @invEditProduct.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get invEditProduct;

  /// No description provided for @invArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get invArchive;

  /// No description provided for @invArchiveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive item?'**
  String get invArchiveConfirmTitle;

  /// No description provided for @invArchiveConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This hides the item from the catalog while preserving past history.'**
  String get invArchiveConfirmMessage;

  /// No description provided for @invNameAr.
  ///
  /// In en, this message translates to:
  /// **'Arabic name'**
  String get invNameAr;

  /// No description provided for @invNameEn.
  ///
  /// In en, this message translates to:
  /// **'English name'**
  String get invNameEn;

  /// No description provided for @invCodePrefix.
  ///
  /// In en, this message translates to:
  /// **'Code prefix (e.g. SUIT)'**
  String get invCodePrefix;

  /// No description provided for @invProductName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get invProductName;

  /// No description provided for @invBrand.
  ///
  /// In en, this message translates to:
  /// **'Brand (optional)'**
  String get invBrand;

  /// No description provided for @invPurchasePrice.
  ///
  /// In en, this message translates to:
  /// **'Purchase price (EGP)'**
  String get invPurchasePrice;

  /// No description provided for @invSalePrice.
  ///
  /// In en, this message translates to:
  /// **'Sale price (EGP)'**
  String get invSalePrice;

  /// No description provided for @invWholesalePrice.
  ///
  /// In en, this message translates to:
  /// **'Wholesale price (optional)'**
  String get invWholesalePrice;

  /// No description provided for @invIsRentable.
  ///
  /// In en, this message translates to:
  /// **'Available for rent'**
  String get invIsRentable;

  /// No description provided for @invRentalPrice.
  ///
  /// In en, this message translates to:
  /// **'Rental price (EGP)'**
  String get invRentalPrice;

  /// No description provided for @invDeposit.
  ///
  /// In en, this message translates to:
  /// **'Default deposit (EGP)'**
  String get invDeposit;

  /// No description provided for @invSku.
  ///
  /// In en, this message translates to:
  /// **'SKU code (optional)'**
  String get invSku;

  /// No description provided for @invLowStockThreshold.
  ///
  /// In en, this message translates to:
  /// **'Low-stock threshold'**
  String get invLowStockThreshold;

  /// No description provided for @invSearchOrAddColor.
  ///
  /// In en, this message translates to:
  /// **'Search or add color'**
  String get invSearchOrAddColor;

  /// No description provided for @invAddNewColor.
  ///
  /// In en, this message translates to:
  /// **'Add color \"{name}\"'**
  String invAddNewColor(String name);

  /// No description provided for @invColorCodeOptional.
  ///
  /// In en, this message translates to:
  /// **'Barcode color code (optional, e.g. BK)'**
  String get invColorCodeOptional;

  /// No description provided for @invPhotoButton.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get invPhotoButton;

  /// No description provided for @invPhotoSaved.
  ///
  /// In en, this message translates to:
  /// **'Photo saved and queued for cloud upload.'**
  String get invPhotoSaved;

  /// No description provided for @invUnitsButton.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get invUnitsButton;

  /// No description provided for @invAddAutoUnits.
  ///
  /// In en, this message translates to:
  /// **'Auto-generate barcodes'**
  String get invAddAutoUnits;

  /// No description provided for @invAutoCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit count'**
  String get invAutoCountLabel;

  /// No description provided for @invManualBarcodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Manual / scanner barcode (optional)'**
  String get invManualBarcodeLabel;

  /// No description provided for @invAddUnitsAction.
  ///
  /// In en, this message translates to:
  /// **'Add units'**
  String get invAddUnitsAction;

  /// No description provided for @invUnitsAddedMessage.
  ///
  /// In en, this message translates to:
  /// **'Added {count} units.'**
  String invUnitsAddedMessage(int count);

  /// No description provided for @invChangeStatus.
  ///
  /// In en, this message translates to:
  /// **'Change status'**
  String get invChangeStatus;

  /// No description provided for @invHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Movement history'**
  String get invHistoryTitle;

  /// No description provided for @invNoMovements.
  ///
  /// In en, this message translates to:
  /// **'No movements recorded for this unit.'**
  String get invNoMovements;

  /// No description provided for @invSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get invSave;

  /// No description provided for @invEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get invEdit;

  /// No description provided for @catalogAllSizes.
  ///
  /// In en, this message translates to:
  /// **'All sizes'**
  String get catalogAllSizes;

  /// No description provided for @catalogRentableOnly.
  ///
  /// In en, this message translates to:
  /// **'Rentable only'**
  String get catalogRentableOnly;

  /// No description provided for @catalogColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get catalogColors;

  /// No description provided for @catalogRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get catalogRetry;

  /// No description provided for @catalogErrorDuplicateColor.
  ///
  /// In en, this message translates to:
  /// **'Color {name} already exists in the catalog.'**
  String catalogErrorDuplicateColor(String name);

  /// No description provided for @catalogErrorDuplicateBarcode.
  ///
  /// In en, this message translates to:
  /// **'Barcode {barcode} is already assigned to another unit.'**
  String catalogErrorDuplicateBarcode(String barcode);

  /// No description provided for @catalogErrorDeviceNotProvisioned.
  ///
  /// In en, this message translates to:
  /// **'Register this device in Settings first before generating barcodes or seeding starter products.'**
  String get catalogErrorDeviceNotProvisioned;

  /// No description provided for @catalogErrorNotFound.
  ///
  /// In en, this message translates to:
  /// **'The requested catalog item was not found.'**
  String get catalogErrorNotFound;

  /// No description provided for @catalogErrorRequiredField.
  ///
  /// In en, this message translates to:
  /// **'Please complete the required fields.'**
  String get catalogErrorRequiredField;

  /// No description provided for @catalogErrorStorageFull.
  ///
  /// In en, this message translates to:
  /// **'Device storage is full and catalog changes cannot be saved.'**
  String get catalogErrorStorageFull;

  /// No description provided for @catalogErrorDatabase.
  ///
  /// In en, this message translates to:
  /// **'Could not read or save catalog data locally.'**
  String get catalogErrorDatabase;

  /// No description provided for @catalogErrorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Could not load catalog data. Please try again.'**
  String get catalogErrorGeneric;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
