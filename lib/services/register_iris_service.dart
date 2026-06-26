import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:monitor_windows/consts/constants.dart';

import '../models/iris_register_model.dart';
import '../models/iris_response_register_model.dart';

class RegisterIrisService{


  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  Future<IrisResponseRegisterModel> registerDevice(
      RegisterDeviceRequest request) async {
    final uri = Uri.parse('${Constants.IRIS_API_DEV}/Devices/register');

    final response = await http.post(
      uri,
      headers: _headers,
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception('HTTP ${response.statusCode}: ${response.body}');
    }
    final json = jsonDecode(response.body) as Map<String, dynamic>;
    return IrisResponseRegisterModel.fromJson(json);
  }

}