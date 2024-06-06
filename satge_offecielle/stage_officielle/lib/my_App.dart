import 'package:est1/features/student/view/navigation_menu_student.dart';
import 'package:est1/providers/dio_provider.dart';
import 'package:est1/providers/etudiant_service.dart';
import 'package:est1/providers/event_service.dart';
import 'package:est1/providers/user_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:est1/features/authentification/view/onboarding/onboarding_view.dart';
import 'package:est1/utils/theme/theme.dart';
import 'package:est1/features/authentification/model/auth_model.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
                ChangeNotifierProvider(create: (_) => DioProvider()),

        ChangeNotifierProvider(create: (_) => UserService()),
        ChangeNotifierProvider(create: (_) => AuthModel()),
         ChangeNotifierProvider(create: (_) => EventService()),
                  ChangeNotifierProvider(create: (_) => EtudiantService()),

      ],
      child: GetMaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        home: const OnBoardingView(),
        getPages: [
          GetPage(name: '/', page: () => const OnBoardingView()),
          GetPage(name: '/navigation', page: () => const NavigationMenuStudent()), // Ajoutez cette ligne
        ],
        
      ),
    );
  }
}

