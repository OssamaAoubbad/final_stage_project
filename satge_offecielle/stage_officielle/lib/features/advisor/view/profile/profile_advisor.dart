import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:est1/common/widgets/appbar/appbar.dart';
import 'package:est1/common/widgets/image/circulat_image.dart';
import 'package:est1/features/advisor/view/profile/change_name_advisor.dart';
import 'package:est1/features/advisor/view/profile/widgets/profile_menu.dart';
import 'package:est1/features/advisor/view/settings/widgets/section_heading.dart';
import 'package:est1/utils/constants/images_strings.dart';
import 'package:est1/utils/constants/sizes.dart';

class AppProfileScreenAdvisor extends StatelessWidget {
  const AppProfileScreenAdvisor({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CAppBar(showBackArrow: true, title: Text('Profile')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.defaultSpace),
          child: Column(
            children: [
              /// Profile Picture
              SizedBox(
                width: double.infinity,
                child: Column(
                  children: [
                    AppCircularImage(image: AppImages.userImage),
                    TextButton(
                      onPressed: () {},
                      child: const Text('Change Profile Picture'),
                    ),
                  ],
                ),
              ),

              /// Heading Profile Info
              const SizedBox(height: AppSizes.spaceBtwItems),
              const AppSectionHeading(title: 'Profile Information', showActionButton: false),
              const SizedBox(height: AppSizes.spaceBtwItems),
              AppProfileMenu(
                title: 'Center Name',
                value: 'Your Center Name', // Replace with actual center name
                onPressed: () => Get.to(() => const ChangeNameAdvisor()),
              ),
              AppProfileMenu(
                title: 'Matricule',
                value: 'Your Matricule', // Replace with actual matricule
                onPressed: () {},
              ),
              const SizedBox(height: AppSizes.spaceBtwItems),
              const Divider(),
              const SizedBox(height: AppSizes.spaceBtwItems),

              /// Heading Personal Info
              const AppSectionHeading(title: 'Personal Information', showActionButton: false),
              const SizedBox(height: AppSizes.spaceBtwItems),
              AppProfileMenu(
                title: 'Center ID',
                value: 'Your Center ID', // Replace with actual center ID
                icon: Iconsax.copy,
                onPressed: () {},
              ),
              AppProfileMenu(
                title: 'E-mail',
                value: 'your.email@example.com', // Replace with actual email
                onPressed: () {},
              ),
              AppProfileMenu(
                title: 'Phone Number',
                value: 'Your Phone Number', // Replace with actual phone number
                onPressed: () {},
              ),
              const Divider(),
              const SizedBox(height: AppSizes.spaceBtwItems),

              Center(
                child: TextButton(
                  onPressed: () {},
                  child: const Text('Close Account', style: TextStyle(color: Colors.red)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
