import 'package:business_fortune/models/intro_model.dart';
import 'package:business_fortune/modules/controller/intro_controller.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class IntroScreen extends StatelessWidget {
  IntroScreen({super.key});
  final IntroController controller = Get.put(IntroController());
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F6),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: PageView.builder(
                controller: controller.pageController,
                itemCount: controller.pages.length,
                onPageChanged: controller.onPageChanged,
                itemBuilder: (context, index) {
                  return _buildPage(controller.pages[index], index, size);
                },
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 22, 10),
      child: Row(
        children: [
          Container(
            height: 44,
            width: 44,
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.show_chart_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'BUSINESS',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.2,
                    fontFamily: "Nunito",
                    color: Color(0xFF777777),
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  'FORTUNE',
                  style: TextStyle(
                    fontSize: 18,
                    height: 1,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                    fontFamily: "Nunito",
                    color: Color(0xFF161616),
                  ),
                ),
              ],
            ),
          ),

          Obx(() {
            final isLastPage =
                controller.currentPage.value == controller.pages.length - 1;

            if (isLastPage) {
              return const SizedBox.shrink();
            }

            return InkWell(
              onTap: controller.skipIntro,
              borderRadius: BorderRadius.circular(30),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: const Color(0xFFE5E5E5)),
                ),
                child: const Text(
                  'Skip',
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: "Nunito",
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF555555),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildPage(IntroModel page, int index, Size size) {
    final bool isSmallScreen = size.height < 700;

    final double imageHeight = isSmallScreen
        ? size.height * 0.30
        : size.height * 0.34;

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(22, 8, 22, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                '0${index + 1}',
                style: TextStyle(
                  fontSize: 12,
                  fontFamily: "Nunito",
                  fontWeight: FontWeight.w900,
                  color: AppTheme.primaryColor,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                height: 1,
                width: 35,
                color: AppTheme.primaryColor.withValues(alpha: .35),
              ),
              const SizedBox(width: 8),
              Text(
                '0${controller.pages.length}',
                style: const TextStyle(
                  fontSize: 11,
                  fontFamily: "Nunito",
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFAAAAAA),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: AppTheme.primaryColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _getLabel(index),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                  fontFamily: "Nunito",
                  color: AppTheme.primaryColor,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            page.title,
            style: TextStyle(
              fontSize: isSmallScreen ? 34 : 40,
              height: 1.02,
              fontWeight: FontWeight.w900,
              letterSpacing: -1.5,
              fontFamily: "Nunito",
              color: const Color(0xFF111111),
            ),
          ),

          const SizedBox(height: 13),

          Text(
            page.description,
            style: const TextStyle(
              fontSize: 15,
              height: 1.55,
              fontFamily: "Nunito",
              fontWeight: FontWeight.w400,
              color: Color(0xFF6B6B6B),
            ),
          ),
          const SizedBox(height: 20),
          _buildImage(page.image, imageHeight, index),
        ],
      ),
    );
  }

  Widget _buildImage(String image, double height, int index) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        color: const Color(0xFFE8E8E8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .10),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              image,
              fit: BoxFit.cover,
              loadingBuilder: (context, child, loadingProgress) {
                if (loadingProgress == null) {
                  return child;
                }

                return Container(
                  color: const Color(0xFFE9E9E9),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.primaryColor,
                      value: loadingProgress.expectedTotalBytes != null
                          ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                          : null,
                    ),
                  ),
                );
              },

              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: const Color(0xFF202020),
                  child: Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: AppTheme.primaryColor,
                      size: 55,
                    ),
                  ),
                );
              },
            ),

            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: .05),
                    Colors.transparent,
                    Colors.black.withValues(alpha: .55),
                  ],
                ),
              ),
            ),

            Positioned(
              top: 15,
              left: 15,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.trending_up_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _getImageCategory(index),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontFamily: "Nunito",
                        fontWeight: FontWeight.w900,
                        letterSpacing: .8,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Positioned(
              top: 15,
              right: 15,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: .45),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  '0${index + 1}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontFamily: "Nunito",
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),

            Positioned(
              left: 17,
              right: 17,
              bottom: 17,
              child: Text(
                _getImageTitle(index),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  height: 1.2,
                  fontFamily: "Nunito",
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getLabel(int index) {
    switch (index) {
      case 0:
        return 'BUSINESS NEWS';
      case 1:
        return 'MARKET INSIGHTS';
      case 2:
        return 'SMARTER DECISIONS';
      default:
        return 'BUSINESS FORTUNE';
    }
  }

  String _getImageTitle(int index) {
    switch (index) {
      case 0:
        return 'The stories shaping the business world';
      case 1:
        return 'Insights that move markets';
      case 2:
        return 'Knowledge that keeps you ahead';
      default:
        return 'Business news that matters';
    }
  }

  String _getImageCategory(int index) {
    switch (index) {
      case 0:
        return 'NEWS';
      case 1:
        return 'MARKETS';
      case 2:
        return 'MAGAZINE';
      default:
        return 'BUSINESS';
    }
  }

  Widget _buildBottomBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 12, 22, 20),
      child: Row(
        children: [
          SizedBox(
            width: 70,
            child: Obx(
              () => Row(
                children: List.generate(controller.pages.length, (index) {
                  final selected = controller.currentPage.value == index;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    margin: const EdgeInsets.only(right: 6),
                    width: selected ? 27 : 6,
                    height: 5,
                    decoration: BoxDecoration(
                      color: selected
                          ? AppTheme.primaryColor
                          : const Color(0xFFD5D5D5),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }),
              ),
            ),
          ),

          const Spacer(),

          Obx(() {
            final isLastPage =
                controller.currentPage.value == controller.pages.length - 1;
            return Material(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                onTap: controller.nextPage,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 52,
                  padding: const EdgeInsets.symmetric(horizontal: 19),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        isLastPage ? 'Start Reading' : 'Continue',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontFamily: "Nunito",
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 9),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 18,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
