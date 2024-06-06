import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class MessageService extends ChangeNotifier {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://192.168.184.116:80/api',

    connectTimeout: Duration(seconds: 20),
    receiveTimeout: Duration(seconds: 20),
    validateStatus: (status) {
      return status != null && status < 500;
    },
  ));

  List<dynamic> conversations = [];

  Future<Response?> createConversation(String token, int etudiantId, int conseillerId) async {
    try {
      final response = await _dio.post(
        '/conversations',
        data: {'conseiller_id': conseillerId, 'etudiant_id': etudiantId},
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response;
    } catch (error) {
      print("Error creating conversation: $error");
      return null;
    }
  }

  Future<void> loadConversations(String token) async {
    try {
      var response = await _dio.get(
        '/conversations',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      conversations = response.data;
      notifyListeners();
    } catch (error) {
      print("Error loading conversations: $error");
    }
  }

  Future<bool> deleteConversation(String token, int conversationId) async {
    try {
      final response = await _dio.delete(
        '/conversations/$conversationId',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.statusCode == 200;
    } catch (error) {
      print("Error deleting conversation: $error");
      return false;
    }
  }

  Future<List<dynamic>> getConversations(String token) async {
    try {
      final response = await _dio.get(
        '/conversations',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data;
    } catch (error) {
      print("Error fetching conversations: $error");
      return [];
    }
  }

  Future<List<dynamic>> getMessages(String token, int conversationId) async {
    try {
      var response = await _dio.get(
        '/conversations/$conversationId/messages',
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.data;
    } catch (error) {
      print("Error fetching messages: $error");
      return [];
    }
  }

  Future<bool> sendMessage(String token, int conversationId, String content) async {
    try {
      var response = await _dio.post(
        '/messages',
        data: {
          'conversation_id': conversationId,
          'content': content,
        },
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );
      return response.statusCode == 201;
    } catch (error) {
      print("Error sending message: $error");
      return false;
    }
  }
}
