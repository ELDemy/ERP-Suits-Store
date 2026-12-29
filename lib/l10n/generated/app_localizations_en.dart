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
}
