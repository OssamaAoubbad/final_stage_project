import 'package:est1/features/authentification/view/signup/widgets/terms_condition_checkbox.dart';
import 'package:est1/features/student/view/navigation_menu_student.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:est1/utils/constants/sizes.dart';
import 'package:est1/utils/constants/text_strings.dart';
import 'package:est1/utils/validators/validation.dart';

class AppSingUpFormStudent extends StatelessWidget {
  const AppSingUpFormStudent({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final hidePassword = true.obs;
    return Form(
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  validator: (value) => AppValidator.validateFirstName(value),
                  decoration: const InputDecoration(
                    labelText: AppTexts.firstName,
                    prefixIcon: Icon(Iconsax.user),
                  ),
                  expands: false,
                ),
              ),
              const SizedBox(width: AppSizes.spaceBtwInputFields,),
              Expanded(
                child: TextFormField(
                  validator: (value) => AppValidator.validateLastName(value),
                  decoration: const InputDecoration(
                    labelText: AppTexts.lastName,
                    prefixIcon: Icon(Iconsax.user),
                  ),
                  expands: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.spaceBtwInputFields,),
          // Username
          TextFormField(
            validator: (value) => AppValidator.validateUsername(value),
            decoration: const InputDecoration(
              labelText: AppTexts.username,
              prefixIcon: Icon(Iconsax.user_edit),
            ),
            expands: false,
          ),
          const SizedBox(height: AppSizes.spaceBtwInputFields,),
          // Email
          TextFormField(
            validator: (value) => AppValidator.validateEmail(value),
            decoration: const InputDecoration(
              labelText: AppTexts.email,
              prefixIcon: Icon(Iconsax.direct),
            ),
            expands: false,
          ),
          const SizedBox(height: AppSizes.spaceBtwInputFields,),
          // Phone Number
          TextFormField(
            validator: (value) => AppValidator.validatePhoneNumber(value),
            decoration: const InputDecoration(
              labelText: AppTexts.phoneNumber,
              prefixIcon: Icon(Iconsax.call),
            ),
            expands: false,
          ),
          const SizedBox(height: AppSizes.spaceBtwInputFields,),
          // Password
          Obx(
            () => TextFormField(
              validator: (value) => AppValidator.validatePassword(value),
              obscureText: hidePassword.value,
              decoration: InputDecoration(
                  labelText: AppTexts.password,
                  prefixIcon: const Icon(Iconsax.password_check),
                  suffixIcon: IconButton(
                      onPressed: () => hidePassword.value = !hidePassword.value,
                      icon: Icon(hidePassword.value ? Iconsax.eye_slash : Iconsax.eye),
                  ),
              ),
              expands: false,
            ),
          ),
          const SizedBox(height: AppSizes.spaceBtwInputFields,),
          // Terms&Condition Check
          const AppTermAndConditionCheckBox(),
          const SizedBox(height: AppSizes.spaceBtwSections,),
          // Sing Up Button
          SizedBox(width: double.infinity ,child: ElevatedButton(onPressed: () => Get.to(NavigationMenuStudent()), child: const Text(AppTexts.createAccount))),
        ],
      ),
    );
  }
}
