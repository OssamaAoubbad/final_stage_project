import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppointmentService extends ChangeNotifier{
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://192.168.0.142:8000/api',
    validateStatus: (status) {
      return status != null && status < 500;
    },
  ));

  Future<bool> bookAppointment(String date, String day, String time, int conseiller, String token) async {
    try {
      var response = await _dio.post(
        '/book',
        data: {'date': date, 'day': day, 'time': time, 'conseiller_id': conseiller},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.statusCode == 200 && response.data != null;
    } catch (error) {
      print("Erreur lors de la réservation: $error");
      return false;
    }
  }

  Future<dynamic> getAppointments(String token) async {
    try {
      var response = await _dio.get(
        '/appointments',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        if (response.data is List) {
          return {'appointments': response.data};
        } else {
          return response.data;
        }
      } else {
        return 'Error';
      }
    } catch (error) {
      print("Erreur lors de la récupération des rendez-vous: $error");
      return error.toString();
    }
  }

  Future<bool> updateAppointment(int appointmentId, String token, {String? date, String? day, String? time, String? status}) async {
    try {
      Map<String, dynamic> data = {};
      if (date != null) data['date'] = date;
      if (day != null) data['day'] = day;
      if (time != null) data['time'] = time;
      if (status != null) data['status'] = status;

      var response = await _dio.put(
        '/appointments/$appointmentId',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.statusCode == 200;
    } catch (error) {
      print("Erreur lors de la mise à jour du rendez-vous: $error");
      return false;
    }
  }

  Future<bool> deleteAppointment(int appointmentId, String token) async {
    try {
      var response = await _dio.delete(
        '/appointments/$appointmentId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.statusCode == 200;
    } catch (error) {
      print("Erreur lors de la suppression du rendez-vous: $error");
      return false;
    }
  }
}
