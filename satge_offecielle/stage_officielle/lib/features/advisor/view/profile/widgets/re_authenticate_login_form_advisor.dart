import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:est1/utils/constants/sizes.dart';
import 'package:est1/utils/constants/text_strings.dart';
import 'package:est1/utils/validators/validation.dart';

class ReAuthLoginFormCenter extends StatelessWidget {
  const ReAuthLoginFormCenter({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Re-Authenticate User')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          child: Form(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  validator: AppValidator.validateEmail,
                  decoration: const InputDecoration(prefixIcon: Icon(Icons.email), labelText: AppTexts.email),
                ),
                const SizedBox(height: AppSizes.spaceBtwInputFields),
                Obx(
                      () => TextFormField(
                    validator: (value) => AppValidator.validateEmptyText('Password', value),
                    decoration: InputDecoration(
                      labelText: AppTexts.password,
                      prefixIcon: const Icon(Icons.password),
                      suffixIcon: IconButton(
                        onPressed: () {},
                        icon: Icon(Icons.visibility),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.spaceBtwSections),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {},
                    child: const Text("Verify"),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
