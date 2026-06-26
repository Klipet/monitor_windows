import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:monitor_windows/hive_db/hive_db_setting.dart';
import 'package:monitor_windows/models/order_model.dart';

import '../enams/order_result_enum.dart';
import '../utils/file_logger.dart';


class OrderService {
  final _logger = FileLogger();

  Future<(OrderResultEnum, List<OrderModel>)> fetchOrders(int deleteHours) async {
    final url = await HiveDBSetting.getURI();
    if (url == null || url.isEmpty) {
      return (OrderResultEnum.noUrl, <OrderModel>[]);
    }

    try {
      final response = await http.Client().get(
        Uri.parse('$url/json/GetCurrentOrdersList?hours=$deleteHours'),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final orders = (data['OrdersList'] as List)
            .map((e) => OrderModel.fromJson(e))
            .toList();
        return (OrderResultEnum.success, orders);
      }

      _logger.logError('fetchOrders status: ${response.statusCode}');
      return (OrderResultEnum.error, <OrderModel>[]);
    } catch (e) {
      _logger.logError('fetchOrders error: $e');
      return (OrderResultEnum.error, <OrderModel>[]);
    }
  }
}