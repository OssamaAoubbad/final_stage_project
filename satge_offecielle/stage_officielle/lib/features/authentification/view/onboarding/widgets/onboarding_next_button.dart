import 'package:est1/features/authentification/controller/onboarding_controller/onboarding_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:est1/features/authentification/view/login/login_view.dart';
import 'package:est1/utils/constants/colors.dart';
import 'package:est1/utils/constants/sizes.dart';
import 'package:est1/utils/device/device_utility.dart';
import 'package:est1/utils/helper/helper_function.dart';

class OnBoardingNextButton extends StatelessWidget {
  const OnBoardingNextButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final dark = AppHelperFunctions.isDarkMode(context);
    return Positioned(
        bottom: AppDeviceUtils.getBottomNavigationBarHeight(),
        right: AppSizes.defaultSpace,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(shape: const CircleBorder(),backgroundColor: dark ? AppColors.primary : Colors.black),
          onPressed: () => OnBoardingController.instonce.nextPage(),
          child: const Icon(Iconsax.arrow_right_3),
        )
    );
  }
}


