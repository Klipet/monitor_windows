import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:monitor_windows/consts/constants.dart';
import 'package:monitor_windows/enams/iris_status_enum.dart';
import 'package:flutter/material.dart';
import '../hive_db/hive_db_setting.dart';
import '../models/device_assignment_response_model.dart';
import '../utils/file_logger.dart';

class IrisGetAdbService extends ChangeNotifier{
  final _logger = FileLogger();
  Future<(IrisStatusEnum, DeviceAssignmentResponse?)> fetchAdb() async {
    final deviceKey = await HiveDBSetting.getIrisApi();



    try {
      final response = await http.Client().get(
        Uri.parse('${Constants.IRIS_API_DEV}/PlayerSync/$deviceKey/sync'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
       final responseData = DeviceAssignmentResponse.fromJson(data);
        notifyListeners();
        return (IrisStatusEnum.success, responseData);
      }

      _logger.logError('fetchAdb status: ${response.statusCode}');
      return (IrisStatusEnum.error, null);
    } catch (e) {
      _logger.logError('fetchAdb error: $e');
      return (IrisStatusEnum.error, null);
    }

  }
}