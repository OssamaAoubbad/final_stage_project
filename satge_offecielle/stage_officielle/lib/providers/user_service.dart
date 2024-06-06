import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserService extends ChangeNotifier{
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://192.168.184.116:80/api',
    validateStatus: (status) {
      return status != null && status < 500;
    },
  ));

  Future<bool> getToken(String email, String password) async {
    try {
      Response response = await _dio.post(
        '/login',
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200 && response.data != null) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final token = response.data as String;
        await prefs.setString('token', token);
        return true;
      } else {
        return false;
      }
    } catch (error) {
      print("Erreur lors de la récupération du token: $error");
      return false;
    }
  }
Future<Map<String, dynamic>> getUser(String token) async {
  try {
    var response = await _dio.get(
      '/user',
      options: Options(headers: {'Authorization': 'Bearer $token'}),
    );

    if (response.statusCode == 200 && response.data != null) {
       final SharedPreferences prefs = await SharedPreferences.getInstance();
      final userId = response.data['user']['id']; // Assurez-vous que 'user' et 'id' sont les bons chemins

      await prefs.setInt('userId', userId);
      return response.data as Map<String, dynamic>;
    } else {
      throw Exception('Failed to load user data');
    }
  } catch (error) {
    print("Erreur lors de la récupération des données utilisateur: $error");
    throw Exception('Error fetching user data');
  }
}

  Future<bool> updateUser(String token, Map<String, dynamic> data) async {
    try {
      var response = await _dio.put(
        '/user',
        data: data,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      return response.statusCode == 200;
    } catch (error) {
      print("Erreur lors de la mise à jour du profil utilisateur: $error");
      return false;
    }
  }

  Future<bool> updateProfilePhoto(String token, File profilePhoto) async {
    try {
      String fileName = profilePhoto.path.split('/').last;
      FormData formData = FormData.fromMap({
        'profile_photo': await MultipartFile.fromFile(profilePhoto.path, filename: fileName),
      });

      var response = await _dio.post(
        '/user/profile-photo',
        data: formData,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data != null) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('profile_photo_url', response.data['profile_photo_url']);
        return true;
      } else {
        print("Failed to update profile photo: ${response.statusCode} ${response.data}");
        return false;
      }
    } catch (error) {
      print("Erreur lors de la mise à jour de la photo de profil: $error");
      return false;
    }
  }

 

  Future<bool> registerUser(String username, String email, String password) async {
    try {
      var response = await _dio.post(
        '/register',
        data: {'name': username, 'email': email, 'password': password},
      );
      return response.statusCode == 201 && response.data != null;
    } catch (error) {
      print("Erreur lors de l'inscription: $error");
      return false;
    }
  }

  Future<bool> logout(String token) async {
    try {
      var response = await _dio.post('/logout',
          options: Options(headers: {'Authorization': 'Bearer $token'}));

      return response.statusCode == 200;
    } catch (error) {
      print("Error during logout: $error");
      return false;
    }
  }
}
