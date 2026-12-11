/// `firstWhereOrNull`-style helper without depending on `package:collection`
/// just for this — used wherever a form needs to preselect an existing
/// related record (e.g. a bed/meter's current room) from a loaded list.
extension FirstOrNull<T> on Iterable<T> {
  T? firstOrNullSafe() {
    final it = iterator;
    return it.moveNext() ? it.current : null;
  }
}
