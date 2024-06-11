import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class EventService extends ChangeNotifier{
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://192.168.28.116:80/api',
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
   Future<String> submitFeedback(String token, int eventId, int etudiant_id,int rating, String feedback,String user) async {
    
 var response = await _dio.post(
        '/feed',
        data: {
        'etudiant_id': etudiant_id, // Adjust this based on your actual data structure
        'event_id': eventId,
        'rating': rating,
        'reviews': feedback,
        'reviewed_by': user, // Adjust this if necessary
        'status': 'completed', // Adjust this if necessary
      },
        options: Options(headers: {'Authorization': 'Bearer $token'}));
      

    if (response.statusCode == 201) {
      return 'Success';
    } else {
      return 'Error';
    }
  }

}
