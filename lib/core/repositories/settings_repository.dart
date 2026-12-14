import '../../data/models/hostel_settings.dart';
import '../network/api_client.dart';

/// Talks to `/api/pg/settings/*` — the mobile counterpart of the web's
/// Admin\Controller\HostelOwner\SettingController (GST, bank, Razorpay,
/// SMTP/SMTP2GO, SMS, WhatsApp). Payment-method toggles live on
/// [PropertyRepository.updatePaymentMethods] instead — that endpoint is on
/// PropertyController, not SettingController, on the backend too. Email
/// Template management stays web-only; not covered here.
class SettingsRepository {
  SettingsRepository(this._client);

  final ApiClient _client;

  Future<HostelSettings> get() async {
    final body = await _client.get('/pg/settings');
    return HostelSettings.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<HostelSettings> updateLocalization({
    required String currency,
    required String timezone,
    required String themePreference,
  }) async {
    final body = await _client.post('/pg/settings/localization', data: {
      'currency': currency,
      'timezone': timezone,
      'themePreference': themePreference,
    });
    return HostelSettings.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<HostelSettings> updateGst({String? gstin, String? gstLegalName, String? gstAddress}) async {
    final body = await _client.post('/pg/settings/gst', data: {
      'gstin': gstin,
      'gstLegalName': gstLegalName,
      'gstAddress': gstAddress,
    });
    return HostelSettings.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<HostelSettings> updateBank({
    String? bankAccountHolderName,
    String? bankAccountNumber,
    String? bankIfsc,
    String? bankName,
    String? bankBranch,
  }) async {
    final body = await _client.post('/pg/settings/bank', data: {
      'bankAccountHolderName': bankAccountHolderName,
      'bankAccountNumber': bankAccountNumber,
      'bankIfsc': bankIfsc,
      'bankName': bankName,
      'bankBranch': bankBranch,
    });
    return HostelSettings.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// [keySecret] left null/blank keeps the existing stored value.
  Future<HostelSettings> updateRazorpay({required bool enabled, String? keyId, String? keySecret}) async {
    final body = await _client.post('/pg/settings/razorpay', data: {
      'enabled': enabled,
      'keyId': keyId,
      'keySecret': keySecret,
    });
    return HostelSettings.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// [password] left null/blank keeps the existing stored value.
  Future<HostelSettings> updateSmtp({
    required bool enabled,
    String? host,
    int? port,
    String? username,
    String? password,
    String encryption = 'tls',
    String? fromAddress,
  }) async {
    final body = await _client.post('/pg/settings/smtp', data: {
      'enabled': enabled,
      'host': host,
      'port': port,
      'username': username,
      'password': password,
      'encryption': encryption,
      'fromAddress': fromAddress,
    });
    return HostelSettings.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// [apiKey] left null/blank keeps the existing stored value.
  Future<HostelSettings> updateSmtp2Go({required bool enabled, String? fromAddress, String? apiKey}) async {
    final body = await _client.post('/pg/settings/smtp2go', data: {
      'enabled': enabled,
      'fromAddress': fromAddress,
      'apiKey': apiKey,
    });
    return HostelSettings.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// [authToken] left null/blank keeps the existing stored value.
  Future<HostelSettings> updateSms({
    required bool enabled,
    String? accountSid,
    String? authToken,
    String? fromNumber,
  }) async {
    final body = await _client.post('/pg/settings/sms', data: {
      'enabled': enabled,
      'accountSid': accountSid,
      'authToken': authToken,
      'fromNumber': fromNumber,
    });
    return HostelSettings.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// [apiKey] left null/blank keeps the existing stored value.
  Future<HostelSettings> updateWhatsapp({required bool enabled, String? apiKey, String? fromNumber}) async {
    final body = await _client.post('/pg/settings/whatsapp', data: {
      'enabled': enabled,
      'apiKey': apiKey,
      'fromNumber': fromNumber,
    });
    return HostelSettings.fromJson(body['data'] as Map<String, dynamic>);
  }

  Future<void> sendTestEmail(String to) async {
    await _client.post('/pg/settings/send-test-email', data: {'to': to});
  }
}
