import 'dart:ffi';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:est1/utils/constants/sizes.dart';
import 'package:est1/utils/constants/text_strings.dart';

class AppTermAndConditionCheckBox extends StatelessWidget {
  const AppTermAndConditionCheckBox({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final privacyPolicy = false.obs;
    return Row(
      children: [
        SizedBox(width: 24,height: 24,child: Obx(() => Checkbox(value: privacyPolicy.value, onChanged: (value) => privacyPolicy.value = !privacyPolicy.value))),
        const SizedBox(width: AppSizes.spaceBtwItems,),
        Text.rich(TextSpan(
          children: [
            TextSpan(text: '${AppTexts.iAgreeTo} ',style: Theme.of(context).textTheme.bodySmall),
            TextSpan(text: '${AppTexts.privacyPolicy} ',style: Theme.of(context).textTheme.bodyMedium),
            TextSpan(text:  'and ',style: Theme.of(context).textTheme.bodySmall),
            TextSpan(text: AppTexts.termsOfUse,style: Theme.of(context).textTheme.bodyMedium),
          ],
        ),
        ),
      ],
    );
  }
}
