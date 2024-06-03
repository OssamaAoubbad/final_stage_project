import 'package:est1/providers/dio_provider.dart';
import 'package:flutter/material.dart';

class AuthModel extends ChangeNotifier {
  bool _isLogin = false;
  Map<String, dynamic> user = {}; // Update user details when login
  Map<String, dynamic> conseiller = {}; // Update conseiller details when login

  Map<String, dynamic> appointment =
      {}; // Update upcoming appointment when login
  bool get isLogin => _isLogin;

  Map<String, dynamic> get getAppointment => appointment;
  Map<String, dynamic> get getConseiller => conseiller;

  Map<String, dynamic> get getUser => user;

  // Fetch user profile
  Future<void> fetchUserProfile(String token, DioProvider dioProvider) async {
    final userData = await dioProvider.getUser(token);
    user = userData;
    notifyListeners();
  }

  // When login success, update the status
  void loginSuccess(
      Map<String, dynamic> userData, Map<String, dynamic> appointmentInfo,Map<String, dynamic> conseillerData) {
    _isLogin = true;
    user = userData;
    appointment = appointmentInfo;
    conseiller = conseillerData;
    notifyListeners();
  }
}
