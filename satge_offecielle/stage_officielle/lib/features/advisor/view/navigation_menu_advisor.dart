import 'package:est1/features/advisor/view/chat/chat_list_conseiller.dart';
import 'package:est1/features/appointments/view/appointment_conseiller.dart';
import 'package:est1/features/events/view/event_page.dart';
import 'package:est1/features/advisor/view/home/home_advisor.dart';
import 'package:est1/features/advisor/view/settings/settings_advisor.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class NavigationMenuConseiller extends StatelessWidget {
  const NavigationMenuConseiller({Key? key}) : super(key: key);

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
    HomePageConseiller(), // Replace with actual home page for conseiller
AppointmentPageConseiller(),   
 const EventsPage(), // Replace with actual appointment page for conseiller
    ChatListScreenConseiller(), // Chat screen for conseillers
    AppSettingsAdvisorScreen(), // Replace with actual settings page for conseiller
  ];
}
