import 'package:est1/features/authentification/controller/onboarding_controller/onboarding_controller.dart';
import 'package:est1/features/authentification/view/onboarding/widgets/onboarding_dot_navigation.dart';
import 'package:est1/utils/constants/colors.dart';
import 'package:est1/utils/constants/sizes.dart';
import 'package:est1/utils/device/device_utility.dart';
import 'package:est1/utils/helper/helper_function.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:est1/features/authentification/view/onboarding/widgets/onbarding_page.dart';
import 'package:est1/features/authentification/view/onboarding/widgets/onboarding_next_button.dart';
import 'package:est1/utils/constants/images_strings.dart';
import 'package:est1/utils/constants/text_strings.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

class OnBoardingView extends StatelessWidget {
  const OnBoardingView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnBoardingController());
    return Scaffold(
      body: Stack(
        children: [
          //horizontal scrollable pages
          PageView(
            controller: controller.pageController,
            onPageChanged: controller.updatePageIndicator,
            children: const [
              OnBoardingPage(
                img: AppImages.onBoardingImage1,
                title: AppTexts.onBoardingTitle1,
                subTitle: AppTexts.onBoardingSubTitle1,
              ),
              OnBoardingPage(
                img: AppImages.onBoardingImage2,
                title: AppTexts.onBoardingTitle2,
                subTitle: AppTexts.onBoardingSubTitle2,
              ),
              OnBoardingPage(
                img: AppImages.onBoardingImage3,
                title: AppTexts.onBoardingTitle3,
                subTitle: AppTexts.onBoardingSubTitle3,
              ),
            ],
          ),

          //skip button
          Positioned(
              top: AppDeviceUtils.getAppBarHeight(),
              right: AppSizes.defaultSpace,
              child: TextButton(
                onPressed: () => OnBoardingController.instonce.skipPage(),
                child: Text("Skip"),
              )),

          //dot navigation smoothpageindicator
          OnBoardinDotNavigation(),


          //sircular button
          const OnBoardingNextButton(),
        ],
      ),
    );
  }
}

