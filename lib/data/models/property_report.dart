/// Thin wrapper over the reports summary JSON — the payload is intentionally
/// rich/nested (occupancy, tenants, revenue, expenses, profit, payments,
/// complaints, attendance/gate-pass, food, ac-meter, charts), so rather than
/// a fully-typed model for every nested metric, this exposes just the
/// top-level sections the mobile summary screen actually renders.
class PropertyReport {
  const PropertyReport(this.raw);

  factory PropertyReport.fromJson(Map<String, dynamic> json) => PropertyReport(json);

  final Map<String, dynamic> raw;

  Map<String, dynamic> get occupancy => (raw['occupancy'] as Map<String, dynamic>?) ?? const {};
  Map<String, dynamic> get revenue => (raw['revenue'] as Map<String, dynamic>?) ?? const {};
  Map<String, dynamic> get profit => (raw['profit'] as Map<String, dynamic>?) ?? const {};
  Map<String, dynamic> get payments => (raw['payments'] as Map<String, dynamic>?) ?? const {};
  Map<String, dynamic> get complaints => (raw['complaints'] as Map<String, dynamic>?) ?? const {};
  Map<String, dynamic> get tenants => (raw['tenants'] as Map<String, dynamic>?) ?? const {};
  Map<String, dynamic> get charts => (raw['charts'] as Map<String, dynamic>?) ?? const {};

  String get periodFrom => (raw['period'] as Map<String, dynamic>?)?['from'] as String? ?? '';
  String get periodTo => (raw['period'] as Map<String, dynamic>?)?['to'] as String? ?? '';
}
