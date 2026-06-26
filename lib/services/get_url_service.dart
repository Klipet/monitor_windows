import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:monitor_windows/hive_db/hive_db_setting.dart';
import 'package:monitor_windows/models/get_url_post_model.dart';
import 'package:monitor_windows/models/register_response_model.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:system_info2/system_info2.dart';

import '../consts/constants.dart';
import '../enams/get_url_result_enum.dart';
import '../utils/file_logger.dart';


class GetUrlService {
  static const String _applicationVersion = '1.0.0';
  static const String _salePointAddress = '123 Main St';
  static const String _workplace = 'Office';
  static const String _publicIpUrl = 'https://api.ipify.org?format=json';

  final _fileLogger = FileLogger();


  Future<GetUrlResultEnum> getUrl() async {
    try {
      await HiveDBSetting.init();
      final deviceInfo = await _buildDeviceInfo();
      final response = await _postDeviceInfo(deviceInfo);
      return _parseResponse(response);
    } on HttpException {
      _fileLogger.logError('HttpException');
      return GetUrlResultEnum.serverError;
    } on IOException {
      _fileLogger.logError('IOException');
      return GetUrlResultEnum.serverError;
    } catch (e) {
      _fileLogger.logError('Catch: $e');
      return GetUrlResultEnum.licenseRequired;
    }
  }

  Future<GetUrlPostModel> _buildDeviceInfo() async {
    final arch = SysInfo.kernelArchitecture.name;
    return GetUrlPostModel(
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
      licenseActivationCode: '',
      lastAuthorizedUser: '',
      licenseID: await HiveDBSetting.getLicenseID()??'',
    );
  }

  Future<String> _getPrivateIP() async {
    final info = NetworkInfo();
    return await info.getWifiIP() ?? await info.getWifiGatewayIP() ?? 'Unknown';
  }

  Future<http.Response> _postDeviceInfo(GetUrlPostModel deviceInfo) {
    final url = Uri.parse('${Constants.API_LICENSE}GetURI');
    final basicAuth = 'Basic ${base64Encode(utf8.encode('${Constants.USERNAME}:${Constants.PASSWORD}'))}';
    final body = jsonEncode(deviceInfo.toJson());

    _fileLogger.logInfo('URL: $url');
    _fileLogger.logInfo('BODY: $body');  // <-- добавь это

    return http.post(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': basicAuth,
      },
      body: body,
    );
  }

  GetUrlResultEnum _parseResponse(http.Response response) {
    switch (response.statusCode) {
      case 200:
        return _parse200(response);
      case 400:
        _fileLogger.logError(response.body);
        return GetUrlResultEnum.serverError;
      case 404:
        _fileLogger.logError(response.body);
        return GetUrlResultEnum.serverError;
      case 502:
        _fileLogger.logError(response.body);
        return GetUrlResultEnum.serverError;
      default:
        _fileLogger.logError('Unexpected status: ${response.statusCode}');
        return GetUrlResultEnum.licenseRequired;
    }
  }

  GetUrlResultEnum _parse200(http.Response response) {
    final urlResponse = RegisterResponseModel.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
    if (urlResponse.errorCode == 0) {
      HiveDBSetting.setURI(urlResponse.appData.uri);
      return GetUrlResultEnum.success;
    }
    _fileLogger.logError('errorCode: ${urlResponse.errorCode}');
    return GetUrlResultEnum.licenseRequired;
  }

  Future<String> _getPublicIP() async {
    try {
      final response = await http.get(Uri.parse(_publicIpUrl));
      if (response.statusCode == 200) {
        return jsonDecode(response.body)['ip'] as String;
      }
    } catch (e) {
      _fileLogger.logError('getPublicIP error: $e');
    }
    return 'Unknown';
  }

  Future<GetUrlResultEnum> refreshUrl() async {
    try {
      final deviceInfo = await _buildDeviceInfo();
      final response = await _postDeviceInfo(deviceInfo);
      return _parseResponse(response);
    } catch (e) {
      _fileLogger.logError('refreshUrl error: $e');
      return GetUrlResultEnum.serverError;
    }
  }
}