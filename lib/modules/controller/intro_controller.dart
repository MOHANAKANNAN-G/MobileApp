import 'package:business_fortune/models/intro_model.dart';
import 'package:business_fortune/routes/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class IntroController extends GetxController {
  final PageController pageController = PageController();

  final currentPage = 0.obs;

  final List<IntroModel> pages = [
    IntroModel(
      title: 'Stay Informed',
      description: 'Get the latest business news, breaking stories and important developments from around the world.',
      image: 'https://images.unsplash.com/photo-1504711434969-e33886168f5c?auto=format&fit=crop&w=1200&q=85',
    ),

    IntroModel(
      title: 'Understand Markets',
      description: 'Follow markets, finance and economic trends with insights that help you make smarter decisions.',
      image: 'https://images.unsplash.com/photo-1611974789855-9c2a0a7236a3?auto=format&fit=crop&w=1200&q=85',
    ),

    IntroModel(
      title: 'Explore Magazine',
      description: 'Discover inspiring stories, influential leaders, technology, startups and ideas shaping the future.',
      image: 'https://images.unsplash.com/photo-1542744173-8e7e53415bb0?auto=format&fit=crop&w=1200&q=85',
    ),
  ];

  void onPageChanged(int index) {
    currentPage.value = index;
  }

  void nextPage() {
    if (currentPage.value < pages.length - 1) {
      pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeOutCubic,
      );
    } else {
      goToHome();
    }
  }

  void skipIntro() {
    goToHome();
  }

  void goToHome() {
    Get.offAllNamed(AppRoutes.home);
  }

  @override
  void onClose() {
    pageController.dispose();
    super.onClose();
  }
}
