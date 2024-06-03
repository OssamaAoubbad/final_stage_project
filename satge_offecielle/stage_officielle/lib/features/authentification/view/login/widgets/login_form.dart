import 'package:est1/features/authentification/view/signup/student/singup_student_view.dart';
import 'package:est1/providers/appointment_service.dart';

import 'package:est1/features/advisor/view/navigation_menu_advisor.dart';
import 'package:est1/features/authentification/model/auth_model.dart';
import 'package:est1/features/student/view/navigation_menu_student.dart';
import 'package:est1/utils/popups/loaders.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:est1/common/components/button.dart';
import 'package:est1/features/authentification/view/password_configuration/forget_password.dart';
import 'package:est1/providers/dio_provider.dart';
import 'package:est1/utils/constants/sizes.dart';
import 'package:est1/utils/constants/text_strings.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  _LoginFormState createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passController = TextEditingController();
  final RxBool hidePassword = true.obs;
  final RxBool rememberMe = false.obs;
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    DioProvider dioProvider = Provider.of<DioProvider>(context, listen: false);

    return Form(
      key: _formKey,
      child: Padding(
        padding:
            const EdgeInsets.symmetric(vertical: AppSizes.spaceBtwSections),
        child: Column(
          children: [
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                prefixIcon: Icon(Iconsax.direct_right),
                labelText: AppTexts.email,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your email';
                } else if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
            ),
            const SizedBox(height: AppSizes.spaceBtwInputFields),
            Obx(() => TextFormField(
                  controller: _passController,
                  obscureText: hidePassword.value,
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Iconsax.password_check),
                    labelText: AppTexts.password,
                    suffixIcon: IconButton(
                      onPressed: () => hidePassword.toggle(),
                      icon: Icon(
                          hidePassword.value ? Iconsax.eye_slash : Iconsax.eye),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    }
                    return null;
                  },
                )),
            const SizedBox(height: AppSizes.spaceBtwInputFields / 2),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Obx(() => Checkbox(
                          value: rememberMe.value,
                          onChanged: (value) => rememberMe.toggle(),
                        )),
                    const Text(AppTexts.rememberMe),
                  ],
                ),
                TextButton(
                  onPressed: () => Get.to(() => const ForgetPasswordScreen()),
                  child: Text(AppTexts.forgotPassword,
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
              ],
            ),
            const SizedBox(height: AppSizes.spaceBtwSections),
            _isLoading
                ? const CircularProgressIndicator()
                : Button(
                    title: 'Sign In',
                    onPressed: () => _signIn(dioProvider),
                    disable: false,
                    width: double.infinity,
                    disabled: false,
                  ),
/*
                : SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                child: Text('Sign In'),
                onPressed: () => _signIn(dioProvider),
              ),
            ),*/
            const SizedBox(height: AppSizes.spaceBtwItems),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Get.to(() => const SingUpScreenStudent()),
                child: const Text(AppTexts.createAccount),
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwItems),
          ],
        ),
      ),
    );
  }

  Future<void> _signIn(DioProvider dioProvider) async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _isLoading = true;
      });

      try {
        bool isLoggedIn = await dioProvider.getToken(
            _emailController.text, _passController.text);
        if (isLoggedIn) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          String? token = prefs.getString('token');

          if (token != null) {
            final userData = await dioProvider.getUser(token);
            final appointmentInfo = await dioProvider.getAppointments(token);
            final conseillerInfo = await dioProvider.getConseillers(token);
            Provider.of<AuthModel>(context, listen: false)
                .loginSuccess(userData, appointmentInfo, conseillerInfo);
            print(userData);
            // Extract user type correctly from the user data
            final userType = userData['user']['type'];

            if (userType == 'etudiant') {
              Get.offAll(
                  () => NavigationMenuStudent()); // Redirect to student home
            } else if (userType == 'conseiller') {
              Get.offAll(() =>
                  NavigationMenuConseiller()); // Redirect to conseiller home
            } else {
              print('Unknown user type');
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('Unknown user type, please try again.'),
                backgroundColor: Colors.red,
              ));
            }
          } else {
            print('Token not found.');
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('Token not found, please try again.'),
              backgroundColor: Colors.red,
            ));
          }
        } else {
          AppLoaders.errorSnackBar(
              title: "Login Failed", message: "'Login Failed'");
        }
      } catch (e) {
        print('Error during login: $e');
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ));
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
