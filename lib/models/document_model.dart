enum DocumentType {
  passport,
  idCard,
  bankAccount,
  ssn,
  learnerPermit,
  insurance,
  visionTest,
  birthCertificate,
  taxForm,
  workPermit,
  proofOfResidence,
  immunizationRecord,
}

class Document {
  final String id;
  final String name;
  final DocumentType type;
  final DateTime? expirationDate;
  final bool isVerified;
  final String infoSnippet;
  final String? filePath;

  Document({
    required this.id,
    required this.name,
    required this.type,
    this.expirationDate,
    this.isVerified = false,
    required this.infoSnippet,
    this.filePath,
  });

  bool get isExpiringSoon {
    if (expirationDate == null) return false;
    final daysUntilExpiration = expirationDate!.difference(DateTime.now()).inDays;
    return daysUntilExpiration >= 0 && daysUntilExpiration <= 30;
  }
}
