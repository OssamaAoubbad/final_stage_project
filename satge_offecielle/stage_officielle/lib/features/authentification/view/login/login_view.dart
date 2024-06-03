import 'package:flutter/material.dart';
import 'package:est1/common/styles/spacing_style.dart';


import 'widgets/login_form.dart';
import 'widgets/login_header.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: AppSpacingStyle.paddingWithAppBarHeight,
          child: Column(
            /// logo, title ,subtitle
            children: [
              const LoginHeader(),

              LoginForm(),
            ],
          ),
        ),
      ),
    );
  }
}