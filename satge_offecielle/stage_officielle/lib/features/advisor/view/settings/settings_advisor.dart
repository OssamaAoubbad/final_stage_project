import 'package:est1/features/advisor/view/settings/calendar.dart';
import 'package:est1/features/authentification/view/login/login_view.dart';
import 'package:est1/features/notification/view/notificationView.dart';
import 'package:est1/providers/user_service.dart';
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
      await prefs.clear();
      Get.offAll(() => const LoginScreen());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to log out")),
      );
    }
  }

  Future<Map<String, dynamic>> fetchUserProfile(BuildContext context) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final userService = Provider.of<UserService>(context, listen: false);
    return await userService.getUser(token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Map<String, dynamic>>(
        future: fetchUserProfile(context),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No profile data found'));
          } else {
            final profile = snapshot.data!;
            var urlImage = profile['user']['profile_photo_url'] ?? '';
            return SingleChildScrollView(
              child: Column(
                children: [
                  AppPrimaryHeaderContainer(
                    child: Column(
                      children: [
                        const CAppBar(
                          title: Text(
                            'Account',
                            style: TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                        ListTile(
                          leading: AppCircularImage(
                            imageUrl:
                                "http://192.168.28.116$urlImage",
                            width: 80,
                            height: 80,
                          ),
                          title: Text(profile['user']['name'] ?? '',
                              style: Theme.of(context).textTheme.titleLarge),
                          subtitle: Text(profile['user']['email'] ?? '',
                              style: Theme.of(context).textTheme.bodyMedium),
                          trailing: IconButton(
                            onPressed: () => Get.to(
                                () => const AppProfileScreenConseiller()),
                            icon: const Icon(Iconsax.edit,
                                color: AppColors.white),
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
                                  builder: (context) =>
                                      const NotificationScreen()),
                            );
                          },
                        ),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        AppSettingsMenuTile(
                          icon: Iconsax.calendar,
                          title: 'Calendar',
                          subTitle: 'Manage calendar',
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
                                SnackBar(
                                    content: Text('Conseiller ID not found')),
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
                        ),
                        const SizedBox(height: AppSizes.spaceBtwSections * 2.5),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}

class AppCircularImage extends StatelessWidget {
  final String imageUrl;
  final double width;
  final double height;

  const AppCircularImage({
    Key? key,
    required this.imageUrl,
    required this.width,
    required this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: width / 2,
      backgroundImage: imageUrl.isNotEmpty
          ? NetworkImage(imageUrl) as ImageProvider
          : AssetImage('assets/images/users-icon.jpg'),
      onBackgroundImageError: (_, __) =>
          const AssetImage('assets/images/users-icon.jpg'),
    );
  }
}
