final class OpenCashSessionParams {
  const OpenCashSessionParams({required this.openingCash, this.id});

  final int openingCash;
  final String? id;
}

final class CloseCashSessionParams {
  const CloseCashSessionParams({
    required this.sessionId,
    required this.actualCash,
    this.diffNote,
  });

  final String sessionId;
  final int actualCash;
  final String? diffNote;
}

final class ApproveCashDifferenceParams {
  const ApproveCashDifferenceParams({required this.sessionId, this.note});

  final String sessionId;
  final String? note;
}

