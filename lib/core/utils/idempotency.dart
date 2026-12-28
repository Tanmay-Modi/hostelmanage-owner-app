import 'dart:math';

/// A key for one save. Make it when the form opens (or its values change) and
/// send the same one when the owner tries again.
String newIdempotencyKey() {
  final r = Random.secure();
  return [for (var i = 0; i < 32; i++) r.nextInt(16).toRadixString(16)].join();
}
