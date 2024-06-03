import 'package:est1/appointments/view/appointments.dart';
import 'package:est1/events/view/event_page.dart';
import 'package:est1/features/notification/view/notificationView.dart';

import 'package:est1/features/student/view/chat/chat_list_etudiant.dart';
import 'package:est1/features/student/view/home/home_student.dart';
import 'package:est1/features/student/view/settings/settings_student.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class NavigationMenuStudent extends StatelessWidget {
  const NavigationMenuStudent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());
    return Scaffold(
      bottomNavigationBar: Obx(
            () => NavigationBar(
          height: 70,
          elevation: 0,
          selectedIndex: controller.selectedIndex.value,
          onDestinationSelected: (index) => controller.selectedIndex.value = index,
          destinations: const [
            NavigationDestination(icon: Icon(Iconsax.home), label: "Home"),
            NavigationDestination(icon: Icon(Iconsax.calendar), label: "Appoint"),
            NavigationDestination(icon: Icon(Icons.event), label: "Events"),
                        NavigationDestination(icon: Icon(Icons.event), label: "notification"),

            NavigationDestination(icon: Icon(Iconsax.message), label: "Chat"),
            NavigationDestination(icon: Icon(Iconsax.user), label: "Profile"),
          ],
        ),
      ),
      body: Obx(() => controller.screens[controller.selectedIndex.value]),
    );
  }
}

class NavigationController extends GetxController {
  Rx<int> selectedIndex = 0.obs;
  final screens = [

    const HomePage(),
    const AppointmentPage(),
    const EventsPage(), 
    // Add EventsPage to the screens list
const NotificationScreen(), 
    ChatListScreenEtudiant(), // Chat screen for students
   // Replace with the actual NotificationPage
    const AppSettingsStudentScreen(),

 // Replace with actual settings page for student
  ];
}

