import 'package:est1/appointments/view/appointment_conseiller.dart';
import 'package:est1/common/widgets/list_tile/user_profile_tile.dart';
import 'package:est1/features/authentification/view/login/login_view.dart';
import 'package:est1/features/notification/view/notificationView.dart';
import 'package:est1/features/student/view/chat/chat_list_etudiant.dart';
import 'package:est1/features/student/view/profile/profile_student.dart';
import 'package:est1/features/student/view/settings/widgets/section_heading.dart';
import 'package:est1/providers/user_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:est1/common/widgets/appbar/appbar.dart';
import 'package:est1/common/widgets/custom_shapes/container/primary_header_container.dart';
import 'package:est1/utils/constants/colors.dart';
import 'package:est1/utils/constants/sizes.dart';

class AppSettingsStudentScreen extends StatelessWidget {
  const AppSettingsStudentScreen({super.key});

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
    final userService = Provider.of<UserService>(context, listen: false);

    bool loggedOut = await userService.logout(token);
    if (loggedOut) {
      await prefs.clear(); // Clears all data in SharedPreferences
      Get.offAll(() => const LoginScreen()); // Navigates to the login screen
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Failed to log out")),
      );
    }
  }

  Future<Map<String, dynamic>> fetchUserProfile() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? '';
    final userService = Provider.of<UserService>(Get.context!, listen: false);
    return await userService.getUser(token);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<Map<String, dynamic>>(
        future: fetchUserProfile(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData) {
            return const Center(child: Text('No profile data found'));
          } else {
            final profile = snapshot.data!;
            return SingleChildScrollView(
              child: Column(
                children: [
                  AppPrimaryHeaderContainer(
                    child: Column(
                      children: [
                        const CAppBar(
                          title: Text('Account', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ),
                        ListTile(
                          leading: AppCircularImage(
                            imageProvider: NetworkImage(profile['user']['profile_photo_path']),
                            width: 80,
                            height: 80,
                          ),
                          title: Text(profile['user']['name'],
                              style: Theme.of(context).textTheme.titleLarge),
                          subtitle: Text(profile['user']['email'],
                              style: Theme.of(context).textTheme.bodyMedium),
                          trailing: IconButton(
                            onPressed: () => Get.to(() => const AppProfileScreenStudent()),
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
                        const AppSectionHeading(title: "Account Settings", showActionButton: false),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        AppSettingsMenuTile(
                          icon: Iconsax.safe_home,
                          title: "My Address",
                          subTitle: "Safi 20 cue de almane",
                          onTap: () {},
                        ),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        AppSettingsMenuTile(
                          icon: Iconsax.bag_tick,
                          title: 'My Appointments',
                          subTitle: 'In-progress and Completed Appointments',
                          onTap: () {
                              Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>  AppointmentPageConseiller()),
                      );
                          },
                        ),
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
                          icon: Iconsax.security_card,
                          title: 'Account Privacy',
                          subTitle: 'Manage data usage and connected accounts',
                          onTap: () {},
                        ),
                        const SizedBox(height: AppSizes.spaceBtwItems),
                        AppSettingsMenuTile(
                          icon: Iconsax.message,
                          title: 'Message',
                          subTitle: 'Select an advisor and start chat',
                          onTap: () {
                             Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>  ChatListScreenEtudiant()),
                      );
                          },
                        ),
                        const SizedBox(height: AppSizes.spaceBtwSections),
                        OutlinedButton(
                          onPressed: () => showLogoutConfirmation(context),
                          child: const Text('Logout'),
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
  final ImageProvider<Object> imageProvider;
  final double width;
  final double height;

  const AppCircularImage({
    Key? key,
    required this.imageProvider,
    required this.width,
    required this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: width / 2,
      backgroundImage: imageProvider,
    );
  }
}
