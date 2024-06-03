import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService extends ChangeNotifier{
  final Dio _dio = Dio(BaseOptions(baseUrl: 'http://192.168.185.253:80/api'));

  Future<List<dynamic>> fetchNotifications() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';

    final response = await _dio.get(
      '/notifications',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to load notifications');
    }
  }

  Future<void> markAsRead(int id) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String token = prefs.getString('token') ?? '';

    await _dio.post(
      '/notifications/$id/read',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );
  }
}
