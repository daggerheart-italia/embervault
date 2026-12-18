/// Deleting a referenced template would cascade away live encounter state.
class AdversaryInUseException implements Exception {
  const AdversaryInUseException(this.adversaryId);
  final String adversaryId;
  @override
  String toString() =>
      'This adversary is used by an encounter and cannot be deleted.';
}
