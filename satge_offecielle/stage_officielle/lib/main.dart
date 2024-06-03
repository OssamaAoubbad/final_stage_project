import 'dart:async';

import 'package:est1/providers/dio_provider.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'package:est1/my_App.dart';

Future<void> main() async{

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DioProvider()),
        // Add other providers here if needed
      ],
      child: MyApp(),
    ),
  );
}

