import 'package:business_fortune/modules/view/home_screen.dart';
import 'package:business_fortune/modules/view/intro_view.dart';
import 'package:get/get.dart';

import 'app_routes.dart';

class AppPages {
  static final routes = [
    GetPage(name: AppRoutes.intro, page: () => IntroScreen()),
    GetPage(name: AppRoutes.home, page: () => HomeContent()),
  ];
}
