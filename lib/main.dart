import 'package:business_fortune/routes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'routes/app_pages.dart';
import 'routes/app_routes.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'News Magazine',
      theme: AppTheme.lightTheme,
      initialRoute: AppRoutes.intro,
      getPages: AppPages.routes,
    );
  }
}
