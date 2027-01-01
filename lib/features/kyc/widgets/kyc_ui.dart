import '../../../data/models/kyc_document.dart';
import '../../../core/l10n/l10n.dart';

Map<String, String> get kKycSlotLabels => {
  'aadhaar_front': tr('Aadhaar (front)'),
  'aadhaar_back': tr('Aadhaar (back)'),
  'pan': tr('PAN card'),
  'passport': tr('Passport'),
  'voter_id': tr('Voter ID'),
  'driving_license': tr('Driving licence'),
  'college_id': tr('College ID'),
  'company_id': tr('Company ID'),
  'selfie': tr('Selfie with Aadhaar'),
};

String slotLabel(String key) => kKycSlotLabels[key] ?? key.replaceAll('_', ' ');

/// `verified`, `rejected`, `pending` (uploaded, not reviewed) or `missing`.
String slotState(KycSlot s) {
  if (!s.isSubmitted) return 'missing';
  return switch (s.status) { 'verified' || 'approved' => 'verified', 'rejected' => 'rejected', _ => 'pending' };
}

bool docVerified(KycDocument d) =>
    d.overallStatus == 'verified' || (d.slots.values.where((s) => s.isSubmitted).isNotEmpty && d.slots.values.where((s) => s.isSubmitted).every((s) => slotState(s) == 'verified'));
