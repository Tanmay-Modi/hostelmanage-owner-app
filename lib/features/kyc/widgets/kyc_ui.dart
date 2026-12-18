import '../../../data/models/kyc_document.dart';

const kKycSlotLabels = {
  'aadhaar_front': 'Aadhaar (front)',
  'aadhaar_back': 'Aadhaar (back)',
  'pan': 'PAN card',
  'passport': 'Passport',
  'voter_id': 'Voter ID',
  'driving_license': 'Driving licence',
  'college_id': 'College ID',
  'company_id': 'Company ID',
  'selfie': 'Selfie with Aadhaar',
};

String slotLabel(String key) => kKycSlotLabels[key] ?? key.replaceAll('_', ' ');

/// `verified`, `rejected`, `pending` (uploaded, not reviewed) or `missing`.
String slotState(KycSlot s) {
  if (!s.isSubmitted) return 'missing';
  return switch (s.status) { 'verified' || 'approved' => 'verified', 'rejected' => 'rejected', _ => 'pending' };
}

bool docVerified(KycDocument d) =>
    d.overallStatus == 'verified' || (d.slots.values.where((s) => s.isSubmitted).isNotEmpty && d.slots.values.where((s) => s.isSubmitted).every((s) => slotState(s) == 'verified'));
