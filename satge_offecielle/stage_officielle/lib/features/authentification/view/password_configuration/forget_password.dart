import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:est1/utils/constants/sizes.dart';
import 'package:est1/utils/constants/text_strings.dart';

class ForgetPasswordScreen extends StatelessWidget {
  const ForgetPasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Headings
            Text(AppTexts.forgotPasswordTitle,style: Theme.of(context).textTheme.headlineMedium,),
            const SizedBox(height: AppSizes.spaceBtwItems,),
            Text(AppTexts.forgotPasswordSubTitle,style: Theme.of(context).textTheme.bodyMedium,),
            const SizedBox(height: AppSizes.spaceBtwSections * 2,),
            // Text Feild
            Form(
              child: TextFormField(
                decoration: const InputDecoration(
                  labelText: AppTexts.email,
                  prefixIcon: Icon(Iconsax.direct_right),
                ),
              ),
            ),
            const SizedBox(height: AppSizes.spaceBtwSections,),
            // Submit button
            SizedBox(width: double.infinity,child: ElevatedButton(onPressed: (){}, child: const Text("Submit")))
          ],
        ),
      ),
    );
  }
}
