import '../../l10n/generated/app_localizations.dart';

enum AppointmentKind {
  fitting,
  delivery,
  customerReturn,
  laundrySend,
  laundryReceive,
  tailoringSend,
  tailoringReceive;

  bool get isBooking => switch (this) {
    fitting || delivery || customerReturn => true,
    _ => false,
  };

  String label(AppLocalizations l10n) => switch (this) {
    fitting => l10n.fittings,
    delivery => l10n.deliveries,
    customerReturn => l10n.returns,
    laundrySend || tailoringSend => l10n.send,
    laundryReceive || tailoringReceive => l10n.receive,
  };
}

enum PreviewStatus {
  scheduled,
  confirmed,
  readyDelivery,
  awaitingReceipt,
  readyReceipt,
  inProgress;

  String label(AppLocalizations l10n) => switch (this) {
    scheduled => l10n.scheduled,
    confirmed => l10n.confirmed,
    readyDelivery => l10n.readyDelivery,
    awaitingReceipt => l10n.awaitingReceipt,
    readyReceipt => l10n.readyReceipt,
    inProgress => l10n.inProgress,
  };
}

class PreviewAppointment {
  const PreviewAppointment(
    this.kind,
    this.hour,
    this.minute,
    this.titleAr,
    this.titleEn,
    this.noteAr,
    this.noteEn,
    this.reference,
    this.status, {
    this.day = 23,
  });
  final AppointmentKind kind;
  final int day;
  final int hour;
  final int minute;
  final String titleAr;
  final String titleEn;
  final String noteAr;
  final String noteEn;
  final String reference;
  final PreviewStatus status;
  DateTime get date => DateTime(2026, 12, day);
  String title(AppLocalizations l10n) =>
      l10n.localeName == 'ar' ? titleAr : titleEn;
  String note(AppLocalizations l10n) =>
      l10n.localeName == 'ar' ? noteAr : noteEn;
}

const demoAppointments = [
  PreviewAppointment(
    AppointmentKind.fitting,
    10,
    0,
    'عمر فؤاد',
    'Omar Fouad',
    '',
    '',
    'BK-1051',
    PreviewStatus.confirmed,
  ),
  PreviewAppointment(
    AppointmentKind.delivery,
    12,
    30,
    'أدهم كريم',
    'Adham Karim',
    '',
    '',
    'BK-1052',
    PreviewStatus.readyDelivery,
  ),
  PreviewAppointment(
    AppointmentKind.customerReturn,
    15,
    0,
    'يحيى طارق',
    'Yehia Tarek',
    '',
    '',
    'BK-1048',
    PreviewStatus.awaitingReceipt,
  ),
  PreviewAppointment(
    AppointmentKind.laundrySend,
    9,
    0,
    'سموكن أسود',
    'Black tuxedo',
    'إرسال إلى المغسلة',
    'Laundry dispatch',
    'FS-1042',
    PreviewStatus.scheduled,
  ),
  PreviewAppointment(
    AppointmentKind.laundryReceive,
    13,
    0,
    'بدلة رمادي',
    'Charcoal suit',
    'استلام من المغسلة',
    'Laundry pickup',
    'FS-1221',
    PreviewStatus.awaitingReceipt,
  ),
  PreviewAppointment(
    AppointmentKind.tailoringSend,
    11,
    0,
    'تقصير الأكمام',
    'Shorten sleeves',
    'إرسال للخياط',
    'Tailoring dispatch',
    'FS-1186',
    PreviewStatus.scheduled,
  ),
  PreviewAppointment(
    AppointmentKind.tailoringReceive,
    16,
    30,
    'تضييق البنطلون',
    'Take in trousers',
    'استلام من الخياط',
    'Tailoring pickup',
    'FS-1221',
    PreviewStatus.readyReceipt,
  ),
  PreviewAppointment(
    AppointmentKind.tailoringReceive,
    17,
    30,
    'تعديل جاكيت',
    'Jacket alteration',
    'موعد انتهاء التعديلات',
    'Completion deadline',
    'FS-1042',
    PreviewStatus.inProgress,
  ),
  PreviewAppointment(
    AppointmentKind.delivery,
    16,
    0,
    'زياد سامي',
    'Ziad Sami',
    '',
    '',
    'BK-1054',
    PreviewStatus.confirmed,
    day: 25,
  ),
];
