import 'package:est1/conseiller/view/calendar.dart';
import 'package:est1/features/authentification/view/login/login_view.dart';
import 'package:est1/features/notification/view/notificationView.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:est1/common/widgets/appbar/appbar.dart';
import 'package:est1/common/widgets/custom_shapes/container/primary_header_container.dart';
import 'package:est1/common/widgets/image/circulat_image.dart';
import 'package:est1/common/widgets/list_tile/user_profile_tile.dart';
import 'package:est1/features/advisor/view/profile/profile_advisor.dart';
import 'package:est1/features/advisor/view/settings/widgets/section_heading.dart';
import 'package:est1/utils/constants/colors.dart';
import 'package:est1/utils/constants/images_strings.dart';
import 'package:est1/utils/constants/sizes.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../providers/dio_provider.dart';

class AppSettingsAdvisorScreen extends StatelessWidget {
  const AppSettingsAdvisorScreen({super.key});

  Future<void> showLogoutConfirmation(BuildContext context) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    // If the result is true, perform logout
    if (result == true) {
      await performLogout(context);
    }
  }

  Future<void> performLogout(BuildContext context) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final dioProvider = Provider.of<DioProvider>(context, listen: false);

    bool loggedOut = await dioProvider.logout(token);
    if (loggedOut) {
      await prefs.clear(); // Clears all data in SharedPreferences
      Get.offAll(() => const LoginScreen()); // Navigates to the login screen
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to log out")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            AppPrimaryHeaderContainer(
              child: Column(
                children: [
                  CAppBar(
                    title: Text(
                      'Account',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),

                  /// User Profile Card
                  ListTile(
                    leading: AppCircularImage(image: AppImages.userImage),
                    title: Text(
                      'Your Name', // Replace with actual user name
                      style: Theme.of(context).textTheme.titleLarge!,
                    ),
                    subtitle: Text(
                      'your.email@example.com', // Replace with actual user email
                      style: Theme.of(context).textTheme.bodyMedium!,
                    ),
                    trailing: IconButton(
                      onPressed: () =>
                          Get.to(() => const AppProfileScreenAdvisor()),
                      icon: const Icon(Iconsax.edit, color: AppColors.white),
                    ),
                  ),
                  const SizedBox(height: AppSizes.spaceBtwSections),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSizes.defaultSpace),
              child: Column(
                children: [
                  const AppSectionHeading(
                      title: "Account Settings", showActionButton: false),
                  const SizedBox(height: AppSizes.spaceBtwItems),
                  AppSettingsMenuTile(
                    icon: Iconsax.notification,
                    title: 'Notifications',
                    subTitle: 'Set any kind of notification message',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const NotificationScreen()),
                      );
                    },
                  ),

                  const SizedBox(height: AppSizes.spaceBtwItems),
                  AppSettingsMenuTile(
                    icon: Iconsax.calendar,
                    title: 'Calendar',
                    subTitle: 'manage calendar',
                    onTap: () async {
                      SharedPreferences prefs =
                          await SharedPreferences.getInstance();
                      String? token = prefs.getString('token');
                      int? conseillerid = prefs.getInt('userId');
                      print(conseillerid);
                      if (conseillerid != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                CalendarPage(idConseiller: conseillerid),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Conseiller ID not found')),
                        );
                      }
                    },
                  ),

                  const SizedBox(height: AppSizes.spaceBtwItems),

                  AppSettingsMenuTile(
                    icon: Iconsax.security_card,
                    title: 'Account Privacy',
                    subTitle: 'Manage data usage and connected accounts',
                    onTap: () {},
                  ),

                  const SizedBox(height: AppSizes.spaceBtwSections),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => showLogoutConfirmation(context),
                      child: const Text('Logout'),
                    ),
                  ), // SizedBox
                  const SizedBox(height: AppSizes.spaceBtwSections * 2.5),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
