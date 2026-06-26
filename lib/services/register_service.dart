import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:monitor_windows/hive_db/hive_db_setting.dart';
import 'package:monitor_windows/models/register_app_post_model.dart';
import 'package:monitor_windows/models/register_response_model.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:system_info2/system_info2.dart';

import '../consts/constants.dart';
import '../enams/register_result_enum.dart';
import '../utils/file_logger.dart';



class RegisterService {
  static const String _applicationVersion = '1.0.0';
  static const String _salePointAddress = '123 Main St';
  static const String _workplace = 'Office';
  static const String _publicIpUrl = 'https://api.ipify.org?format=json';

  final _logger = FileLogger();

  Future<RegisterResultEnum> register(String licenseCode) async {
    try {
      await HiveDBSetting.init();
      final deviceInfo = await _buildDeviceInfo(licenseCode);
      final response = await _postDeviceInfo(deviceInfo);
      return _parseResponse(response);
    } catch (e) {
      _logger.logError('Register error: $e');
      return RegisterResultEnum.serverError;
    }
  }

  Future<RegisterAppPostModel> _buildDeviceInfo(String licenseCode) async {
    final arch = SysInfo.kernelArchitecture.name;
    return RegisterAppPostModel(
      applicationVersion: _applicationVersion,
      deviceID: arch,
      deviceModel: arch,
      deviceName: SysInfo.kernelName,
      osVersion: '${SysInfo.operatingSystemName} ${SysInfo.operatingSystemVersion}',
      osType: Constants.WaiterAssistant,
      privateIP: await _getPrivateIP(),
      publicIP: await _getPublicIP(),
      salePointAddress: _salePointAddress,
      serialNumber: arch,
      workplace: _workplace,
      licenseActivationCode: licenseCode,
    );
  }

  Future<String> _getPrivateIP() async {
    final info = NetworkInfo();
    return await info.getWifiIP() ?? await info.getWifiGatewayIP() ?? 'Unknown';
  }

  Future<http.Response> _postDeviceInfo(RegisterAppPostModel deviceInfo) {
    final url = Uri.parse('${Constants.API_LICENSE}RegisterApplication');
    final basicAuth = 'Basic ${base64Encode(utf8.encode('${Constants.USERNAME}:${Constants.PASSWORD}'))}';
    return http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': basicAuth,
      },
      body: jsonEncode(deviceInfo.toJson()),
    );
  }

  Future<RegisterResultEnum> _parseResponse(http.Response response) async {
    _logger.logInfo('Status: ${response.statusCode} | Body: ${response.body}');

    if (response.statusCode == 200) {
      return _parse200(response);
    }

    _logger.logError('Register failed: ${response.body}');
    return RegisterResultEnum.invalidLicense;
  }

  Future<RegisterResultEnum> _parse200(http.Response response) async {
    final apiResponse = RegisterResponseModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
    await HiveDBSetting.setURI(apiResponse.appData.uri);
    await HiveDBSetting.setLicenseID(apiResponse.appData.licenseID);
    return RegisterResultEnum.success;
  }

  Future<String> _getPublicIP() async {
    try {
      final response = await http.get(Uri.parse(_publicIpUrl));
      if (response.statusCode == 200) {
        return jsonDecode(response.body)['ip'] as String;
      }
    } catch (e) {
      _logger.logError('getPublicIP error: $e');
    }
    return 'Unknown';
  }
}