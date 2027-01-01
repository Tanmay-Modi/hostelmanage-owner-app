import 'package:dio/dio.dart';

import '../../data/models/hostel_settings.dart';
import '../../data/models/online_payment_settings.dart';
import '../network/api_client.dart';

/// Talks to `/api/pg/settings/*` — the mobile counterpart of the web's
/// Admin\Controller\HostelOwner\SettingController (GST, bank, rent bills,
/// SMTP/SMTP2GO). Payment-method toggles live on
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

  /// Whether the server makes next month's rent bills by itself.
  Future<HostelSettings> updateRentBills({required bool automatic}) async {
    final body = await _client.post('/pg/settings/rent-bills', data: {'automatic': automatic});
    return HostelSettings.fromJson(body['data'] as Map<String, dynamic>);
  }

  /// A field sent empty is cleared.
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

  Future<OnlinePaymentSettings> onlinePayments() async => _online(await _client.get(_onlinePath));

  Future<OnlinePaymentSettings> switchOnlinePayments({required bool enabled}) async =>
      _online(await _client.post('$_onlinePath/switch', data: {'enabled': enabled}));

  /// Sends the owner's details to Razorpay. After a problem it can be sent
  /// again: the server goes on where it stopped.
  Future<OnlinePaymentSettings> connectBank(Map<String, String> details, {bool onlyThisHostel = false}) async =>
      _online(await _client.post('$_onlinePath/connect', data: {...details, 'agree': true, if (onlyThisHostel) 'only_this_hostel': true}, options: _razorpayTimeout));

  /// This hostel goes back to the account of all hostels.
  Future<OnlinePaymentSettings> useMainBank() async => _online(await _client.post('$_onlinePath/use-main'));

  Future<OnlinePaymentSettings> refreshBankStatus() async => _online(await _client.post('$_onlinePath/refresh', options: _razorpayTimeout));

  static const _onlinePath = '/pg/settings/online-payments';

  /// The server asks Razorpay several things before it answers.
  static Options get _razorpayTimeout => Options(receiveTimeout: const Duration(seconds: 60));

  static OnlinePaymentSettings _online(Map<String, dynamic> body) => OnlinePaymentSettings.fromJson(body['data'] as Map<String, dynamic>);

  Future<void> sendTestEmail(String to) async {
    await _client.post('/pg/settings/send-test-email', data: {'to': to});
  }
}
