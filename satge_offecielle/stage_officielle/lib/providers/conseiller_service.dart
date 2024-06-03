import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class ConseillerService extends ChangeNotifier {
  final Dio _dio = Dio(BaseOptions(
        baseUrl: 'http://192.168.0.142:8000/api',

    connectTimeout: Duration(seconds: 10),
    receiveTimeout: Duration(seconds: 10),
    validateStatus: (status) {
      return status != null && status < 500;
    },
  ));

  Future<List<dynamic>> getConseillers(String token) async {
    try {
      final response = await _dio.get(
        '/conseillers',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      if (response.statusCode == 200) {
        return response.data;
      } else {
        return [];
      }
    } catch (error) {
      print("Error fetching conseillers: $error");
      return [];
    }
  }
}
