import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:est1/utils/constants/colors.dart';
import 'package:est1/utils/constants/images_strings.dart';
import 'package:est1/utils/constants/sizes.dart';

class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
          decoration: BoxDecoration(
              border: Border.all(color: AppColors.grey),
              borderRadius: BorderRadius.circular(100)
          ),
          child: IconButton(
            onPressed: () {},
            icon: const Image(
              width: AppSizes.iconMd,
              height: AppSizes.iconMd,
              image: AssetImage(AppImages.googleLogo),
            ),
          ),
        ),
      ],
    );
  }
}



