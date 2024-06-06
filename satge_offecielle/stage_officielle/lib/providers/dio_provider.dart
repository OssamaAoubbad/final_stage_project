import 'dart:io';
import 'package:est1/providers/appointment_service.dart';
import 'package:est1/providers/calendar_service.dart';
import 'package:est1/providers/etudiant_service.dart';
import 'package:est1/providers/event_service.dart';
import 'package:est1/providers/user_service.dart';
import 'package:est1/providers/message_service.dart';
import 'package:est1/providers/conseiller_service.dart';
import 'package:flutter/material.dart';

class DioProvider extends ChangeNotifier {
  final UserService _userService = UserService();
  final AppointmentService _appointmentService = AppointmentService();
  final EventService _eventService = EventService();
  final CalendarService _calendarService = CalendarService();
  final MessageService _messageService = MessageService();
  final ConseillerService _conseillerService = ConseillerService();
    final EtudiantService _etudiantService = EtudiantService();


  // Méthodes utilisateur
  Future<bool> getToken(String email, String password) async {
    return await _userService.getToken(email, password);
  }

  Future<dynamic> getUser(String token) async {
    return await _userService.getUser(token);
  }

  Future<bool> updateUser(String token, Map<String, dynamic> data) async {
    return await _userService.updateUser(token, data);
  }

  Future<bool> updateProfilePhoto(String token, File profilePhoto) async {
    return await _userService.updateProfilePhoto(token, profilePhoto);
  }

  Future<bool> registerUser(String username, String email, String password) async {
    return await _userService.registerUser(username, email, password);
  }

  Future<bool> logout(String token) async {
    return await _userService.logout(token);
  }

  // Méthodes rendez-vous
  Future<bool> bookAppointment(String date, String day, String time, int conseiller, String token) async {
    return await _appointmentService.bookAppointment(date, day, time, conseiller, token);
  }

  Future<dynamic> getAppointments(String token) async {
    return await _appointmentService.getAppointments(token);
  }

  Future<bool> updateAppointment(int appointmentId, String token, {String? date, String? day, String? time, String? status}) async {
    return await _appointmentService.updateAppointment(appointmentId, token, date: date, day: day, time: time, status: status);
  }

  Future<bool> deleteAppointment(int appointmentId, String token) async {
    return await _appointmentService.deleteAppointment(appointmentId, token);
  }

  // Méthodes événements
  Future<dynamic> getEvents(String token) async {
    return await _eventService.getEvents(token);
  }

  Future<dynamic> registerToEvent(String token, int eventId) async {
    return await _eventService.registerToEvent(token, eventId);
  }

  Future<dynamic> unregisterFromEvent(String token, int eventId) async {
    return await _eventService.unregisterFromEvent(token, eventId);
  }

  // Méthodes calendrier
  Future<Map<DateTime, Map<String, bool>>> fetchCalendarData(String token, int idConseiller) async {
    return await _calendarService.fetchCalendarData(token, idConseiller);
  }

  Future<bool> updateCalendarData(String token, int idConseiller, DateTime date, Map<String, bool> timeSlots) async {
    return await _calendarService.updateCalendarData(token, idConseiller, date, timeSlots);
  }

  Future<bool> removePastDays(String token, int idConseiller) async {
    return await _calendarService.removePastDays(token, idConseiller);
  }

  // Méthodes messages
  Future<dynamic> createConversation(String token, int conseillerId, int etudiantId) async {
    return await _messageService.createConversation(token, conseillerId, etudiantId);
  }

  Future<void> loadConversations(String token) async {
    await _messageService.loadConversations(token);
  }

  Future<bool> deleteConversation(String token, int conversationId) async {
    return await _messageService.deleteConversation(token, conversationId);
  }

  Future<List<dynamic>> getConversations(String token) async {
    return await _messageService.getConversations(token);
  }

  Future<List<dynamic>> getMessages(String token, int conversationId) async {
    return await _messageService.getMessages(token, conversationId);
  }

  Future<bool> sendMessage(String token, int conversationId, String content) async {
    return await _messageService.sendMessage(token, conversationId, content);
  }

  // Méthodes conseillers
  Future<List<dynamic>> getConseillers(String token) async {
    return await _conseillerService.getConseillers(token);
  }

 
  // Méthodes etudiants
  Future<List<dynamic>> getEtudiants(String token) async {
    return await _etudiantService.getEtudiants(token);
  }

}
