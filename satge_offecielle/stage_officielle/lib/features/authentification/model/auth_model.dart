import 'dart:convert';
import 'package:est1/providers/dio_provider.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthModel extends ChangeNotifier {
  bool _isLogin = false;
  Map<String, dynamic> user = {};
  Map<String, dynamic> appointment = {};
  List<dynamic> conseiller = [];

  bool get isLogin => _isLogin;

  Map<String, dynamic> get getUser => user;

  Map<String, dynamic> get getAppointment => appointment;
  List<dynamic> get getConseiller => conseiller;

  void loginSuccess(Map<String, dynamic> userData,
      Map<String, dynamic> appointmentInfo, List<dynamic> conseillerInfo) {
    _isLogin = true;

    // Update all these data when login
    user = userData['user']; // Extract user data correctly
    appointment = appointmentInfo;
    conseiller = conseillerInfo;
    notifyListeners();
  }

  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('token')) return;

    final token = prefs.getString('token')!;
    final userData = await DioProvider().getUser(token);
    final appointmentInfo = await DioProvider().getAppointments(token);
        final conseillerInfo = await DioProvider().getConseillers(token);


    if (userData != 'Error' && appointmentInfo != 'Error' && conseillerInfo != 'Error') {
      loginSuccess(userData, appointmentInfo,conseillerInfo);
    }
  }
}
