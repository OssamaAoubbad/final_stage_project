import 'package:est1/features/authentification/view/events/events_view.dart';
import 'package:est1/features/authentification/view/login/login_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class OnBoardingController extends GetxController {
  static OnBoardingController get instonce => Get.find();

  /// Variables
  final pageController = PageController();
  Rx<int> currentPageIndex = 0.obs;

  /// Update Current Index when Page Scroll
  void updatePageIndicator(int index) {
    currentPageIndex.value = index;  // Set the value property of Rx<int>
  }

  /// Jump to the specific dot selected page.
  void dotNavigationClick(int index) {
    currentPageIndex.value = index;  // Set the value property of Rx<int>
    pageController.jumpToPage(index);  // Correct method to navigate pages
  }

  /// Update Current Index & jump to next page
  void nextPage() {
    if (currentPageIndex.value == 2) {
      Get.to(() => const EventsScreen());  // Ensure using lambda for navigation
    } else {
      int nextPage = currentPageIndex.value + 1;
      currentPageIndex.value = nextPage;  // Update the Rx<int> value
      pageController.jumpToPage(nextPage);  // Correct method to navigate pages
    }
  }

  /// Update Current Index & jump to the last Page
  void skipPage() {
    currentPageIndex.value = 2;  // Set the value property of Rx<int>
    pageController.jumpToPage(2);  // Correct method to navigate pages
  }
}
