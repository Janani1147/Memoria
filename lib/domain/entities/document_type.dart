enum DocumentType {
  pdf,
  image,
  screenshot,
  note;

  String get storageValue => name;

  static DocumentType fromStorageValue(String value) {
    return DocumentType.values.firstWhere(
      (t) => t.storageValue == value,
      orElse: () => DocumentType.note,
    );
  }
}
