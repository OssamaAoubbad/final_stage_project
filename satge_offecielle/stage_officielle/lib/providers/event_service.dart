import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class EventService extends ChangeNotifier{
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://192.168.0.142:8000/api',
    validateStatus: (status) {
      return status != null && status < 500;
    },
  ));

  Future<dynamic> getEvents(String token) async {
    try {
      var response = await _dio.get(
        '/events',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        return response.data;
      } else {
        return 'Error';
      }
    } catch (error) {
      print("Erreur lors de la récupération des événements: $error");
      return error.toString();
    }
  }

  Future<dynamic> registerToEvent(String token, int eventId) async {
    try {
      var response = await _dio.post(
        '/events/$eventId/register',
        data: {'event_id': eventId},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.statusCode == 200 && response.data != null ? response.data : 'Error';
    } catch (error) {
      print("Erreur lors de l'inscription à l'événement: $error");
      return 'Error';
    }
  }

  Future<dynamic> unregisterFromEvent(String token, int eventId) async {
    try {
      var response = await _dio.post(
        '/events/$eventId/unregister',
        data: {'event_id': eventId},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.statusCode == 200 && response.data != null ? response.data : 'Error';
    } catch (error) {
      print("Erreur lors de la désinscription de l'événement: $error");
      return 'Error';
    }
  }
}
