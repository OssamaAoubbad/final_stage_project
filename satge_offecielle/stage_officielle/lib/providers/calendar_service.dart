import 'package:dio/dio.dart';
import 'package:intl/intl.dart';

class CalendarService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://192.168.184.116:80/api',
    validateStatus: (status) {
      return status != null && status < 500;
    },
  ));

  Future<Map<DateTime, Map<String, bool>>> fetchCalendarData(String token, int idConseiller) async {
    try {
      var response = await _dio.get(
        '/calendar/data/$idConseiller',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        Map<DateTime, Map<String, bool>> calendarData = {};
        response.data.forEach((date, details) {
          calendarData[DateTime.parse(date)] = Map<String, bool>.from(details);
        });

        return calendarData;
      } else {
        throw Exception('Failed to load calendar data');
      }
    } catch (e) {
      print('Error fetching calendar data: $e');
      throw Exception('Error fetching calendar data');
    }
  }

  Future<bool> updateCalendarData(String token, int idConseiller, DateTime date, Map<String, bool> timeSlots) async {
    try {
      var response = await _dio.post(
        '/calendar/update/$idConseiller',
        data: {
          'date': DateFormat('yyyy-MM-dd').format(date),
          'timeSlots': timeSlots
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating calendar data: $e');
      return false;
    }
  }

  Future<bool> removePastDays(String token, int idConseiller) async {
    try {
      var response = await _dio.post(
        '/calendar/remove-past-days/$idConseiller',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error removing past days: $e');
      return false;
    }
  }

  Future<bool> updateReservation(String token, int conseillerId, String date, String time) async {
    try {
      var response = await _dio.post(
        '/calendar/update-reservation/$conseillerId',
        data: {'date': date, 'time': time},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.statusCode == 200;
    } catch (e) {
      print('Error updating reservation: $e');
      return false;
    }
  }
}
