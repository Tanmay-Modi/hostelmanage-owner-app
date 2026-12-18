/// Mirrors `GET /api/pg/settings` — the mobile counterpart of the web's
/// Admin\Controller\HostelOwner\SettingController. Secret fields (bank
/// account number aside, which isn't actually secret from the owner — see
/// HostelSettingsService's docblock) are never sent back in full; only a
/// `*HasSecret`/`*HasApiKey`/`*HasPassword`/`*HasAuthToken` boolean indicates
/// whether one is already stored, matching the web form's "blank keeps
/// existing" convention.
class HostelSettings {
  const HostelSettings({
    required this.currency,
    required this.timezone,
    required this.themePreference,
    required this.gstin,
    required this.gstLegalName,
    required this.gstAddress,
    required this.bankAccountHolderName,
    required this.bankAccountNumber,
    required this.bankIfsc,
    required this.bankName,
    required this.bankBranch,
    required this.hasBankDetails,
    required this.razorpayEnabled,
    required this.razorpayKeyId,
    required this.razorpayHasSecret,
    required this.upiId,
    required this.paymentMethods,
    required this.smtpEnabled,
    required this.smtpHost,
    required this.smtpPort,
    required this.smtpUsername,
    required this.smtpHasPassword,
    required this.smtpEncryption,
    required this.smtpFromAddress,
    required this.smtp2goEnabled,
    required this.smtp2goFromAddress,
    required this.smtp2goHasApiKey,
    required this.smsEnabled,
    required this.smsAccountSid,
    required this.smsHasAuthToken,
    required this.smsFromNumber,
    required this.whatsappEnabled,
    required this.whatsappHasApiKey,
    required this.whatsappFromNumber,
  });

  factory HostelSettings.fromJson(Map<String, dynamic> json) {
    return HostelSettings(
      currency: json['currency'] as String? ?? 'INR',
      timezone: json['timezone'] as String? ?? 'Asia/Kolkata',
      themePreference: json['themePreference'] as String? ?? 'light',
      gstin: json['gstin'] as String?,
      gstLegalName: json['gstLegalName'] as String?,
      gstAddress: json['gstAddress'] as String?,
      bankAccountHolderName: json['bankAccountHolderName'] as String?,
      bankAccountNumber: json['bankAccountNumber'] as String?,
      bankIfsc: json['bankIfsc'] as String?,
      bankName: json['bankName'] as String?,
      bankBranch: json['bankBranch'] as String?,
      hasBankDetails: json['hasBankDetails'] as bool? ?? false,
      razorpayEnabled: json['razorpayEnabled'] as bool? ?? false,
      razorpayKeyId: json['razorpayKeyId'] as String?,
      razorpayHasSecret: json['razorpayHasSecret'] as bool? ?? false,
      upiId: json['upiId'] as String?,
      paymentMethods: (json['paymentMethods'] as Map?)?.map((k, v) => MapEntry(k.toString(), v == true)) ?? const {},
      smtpEnabled: json['smtpEnabled'] as bool? ?? false,
      smtpHost: json['smtpHost'] as String?,
      smtpPort: (json['smtpPort'] as num?)?.toInt(),
      smtpUsername: json['smtpUsername'] as String?,
      smtpHasPassword: json['smtpHasPassword'] as bool? ?? false,
      smtpEncryption: json['smtpEncryption'] as String? ?? 'tls',
      smtpFromAddress: json['smtpFromAddress'] as String?,
      smtp2goEnabled: json['smtp2goEnabled'] as bool? ?? false,
      smtp2goFromAddress: json['smtp2goFromAddress'] as String?,
      smtp2goHasApiKey: json['smtp2goHasApiKey'] as bool? ?? false,
      smsEnabled: json['smsEnabled'] as bool? ?? false,
      smsAccountSid: json['smsAccountSid'] as String?,
      smsHasAuthToken: json['smsHasAuthToken'] as bool? ?? false,
      smsFromNumber: json['smsFromNumber'] as String?,
      whatsappEnabled: json['whatsappEnabled'] as bool? ?? false,
      whatsappHasApiKey: json['whatsappHasApiKey'] as bool? ?? false,
      whatsappFromNumber: json['whatsappFromNumber'] as String?,
    );
  }

  final String currency;
  final String timezone;
  final String themePreference;

  final String? gstin;
  final String? gstLegalName;
  final String? gstAddress;

  final String? bankAccountHolderName;
  final String? bankAccountNumber;
  final String? bankIfsc;
  final String? bankName;
  final String? bankBranch;
  final bool hasBankDetails;

  final bool razorpayEnabled;
  final String? razorpayKeyId;
  final bool razorpayHasSecret;

  final String? upiId;
  final Map<String, bool> paymentMethods;

  final bool smtpEnabled;
  final String? smtpHost;
  final int? smtpPort;
  final String? smtpUsername;
  final bool smtpHasPassword;
  final String? smtpEncryption;
  final String? smtpFromAddress;

  final bool smtp2goEnabled;
  final String? smtp2goFromAddress;
  final bool smtp2goHasApiKey;

  final bool smsEnabled;
  final String? smsAccountSid;
  final bool smsHasAuthToken;
  final String? smsFromNumber;

  final bool whatsappEnabled;
  final bool whatsappHasApiKey;
  final String? whatsappFromNumber;
}
