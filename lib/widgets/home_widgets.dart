import 'package:business_fortune/common/shimmer.dart';
import 'package:business_fortune/models/recent_news_model.dart';
import 'package:business_fortune/modules/controller/home_controller.dart';
import 'package:business_fortune/modules/view/article_detail_screen.dart';
import 'package:business_fortune/modules/view/category_list.dart';
import 'package:business_fortune/modules/view/featured_company_detail.dart';
import 'package:business_fortune/modules/view/featured_company_screen.dart';
import 'package:business_fortune/modules/view/magazine_detail_screen.dart';
import 'package:business_fortune/modules/view/magazine_view.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:business_fortune/widgets/custom_popup.dart';
import 'package:business_fortune/widgets/story_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_navigation/src/extension_navigation.dart';
import 'package:get/get_navigation/src/routes/transitions_type.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:shimmer/shimmer.dart';
import 'package:html/parser.dart' show parse;
import 'package:cached_network_image/cached_network_image.dart';

Widget newsItem({
  required String image,
  required String title,
  required String category,
  required String time,
  required String id,
}) {
  return GestureDetector(
    onTap: () {
      Get.to(ArticleDetailScreen(id: id));
    },
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFEAEAEA), width: .7)),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: networkImage(image, width: 92, height: 78),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  category.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9,
                    fontFamily: "Nunito",
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                    color: AppTheme.primaryColor,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontFamily: "Nunito",
                    height: 1.25,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF202020),
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  time,
                  style: const TextStyle(
                    fontFamily: "Nunito",
                    fontSize: 10,
                    color: Color(0xFF999999),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 7),

          const Icon(
            Icons.more_vert_rounded,
            color: Color(0xFFAAAAAA),
            size: 19,
          ),
        ],
      ),
    ),
  );
}

Widget buildMagazines(HomeController controller) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 0, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: sectionHeader(
            'Latest Magazines',
            'See all',
            Icons.menu_book_rounded,
            () {
              Get.to(MagazineScreen(scrollController: ScrollController()));
            },
          ),
        ),

        const SizedBox(height: 15),

        SizedBox(
          height: 280,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            itemCount: controller.magazineNews.length,
            separatorBuilder: (_, _) => const SizedBox(width: 13),
            itemBuilder: (context, index) {
              final magazine = controller.magazineNews[index];
              return GestureDetector(
                onTap: () {
                  Get.to(MagazineDetailsScreen(profileId: magazine.magazineId));
                },
                child: Container(
                  width: 160,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: .07),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: magazine.image,
                          fit: BoxFit.fill,
                          placeholder: (context, url) => const Center(
                            //  child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                          errorWidget: (context, url, error) => const Icon(
                            Icons.article,
                            size: 24,
                            color: Colors.grey,
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(11, 8, 11, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              magazine.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                fontFamily: 'Nunito',
                                fontWeight: FontWeight.w800,
                                height: 1.2,
                              ),
                            ),

                            const SizedBox(height: 5),

                            Text(
                              '${magazine.month} ${magazine.year}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11,
                                fontFamily: 'Nunito',
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

Widget highLightedNews(HomeController controller) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(20, 25, 20, 16),
    child: Column(
      children: [
        sectionHeader('HighLighted News', 'Explore', Icons.highlight, () {
          Get.to(CategoryScreen(category: "highlighted"));
        }),
        const SizedBox(height: 12),

        Obx(() {
          if (controller.highlightedNews.isEmpty) {
            return const SizedBox(
              height: 245,
              child: Center(child: CircularProgressIndicator()),
            );
          }

          return SizedBox(
            height: 200,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: controller.highlightedNews.length,
              separatorBuilder: (_, __) => const SizedBox(width: 13),
              itemBuilder: (context, index) {
                final highLightedNews = controller.highlightedNews[index];
                return Container(
                  height: 230,
                  width: MediaQuery.of(context).size.width * 0.82,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: const Color(0xFF181818),
                  ),
                  child: GestureDetector(
                    onTap: () {
                      Get.to(ArticleDetailScreen(id: highLightedNews.id));
                    },
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          networkImage(highLightedNews.image),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  Colors.black.withValues(alpha: .85),
                                ],
                              ),
                            ),
                          ),
                          Positioned(
                            left: 17,
                            right: 17,
                            bottom: 17,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                redBadge(
                                  Icons.auto_stories_rounded,
                                  highLightedNews.category,
                                ),
                                const SizedBox(height: 9),
                                Text(
                                  highLightedNews.headline,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    height: 1.15,
                                    fontFamily: "Nunito",
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  highLightedNews.date,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 11,
                                    fontFamily: "Nunito",
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        }),
      ],
    ),
  );
}

Widget featuredCompaniesSection(HomeController controller) {
  return Obx(
    () => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: sectionHeader(
            'Featured Companies',
            'View All',
            Icons.business,
            () {},
          ),
        ),

        const SizedBox(height: 12),

        if (controller.isFeaturedCompaniesLoading.value)
          featuredCompaniesShimmerCards()
        else if (controller.featuredCompanies.isEmpty)
          const SizedBox.shrink()
        else
          featuredCompaniesList(controller),
      ],
    ),
  );
}

Widget featuredCompaniesList(HomeController controller) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 0, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 20),
          child: sectionHeader(
            'Featured Companies',
            'See all',
            Icons.compare_outlined,
            () {
              Get.to(FeaturedCompaniesScreen());
            },
          ),
        ),

        const SizedBox(height: 15),

        SizedBox(
          height: 215,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 0),
            itemCount: controller.featuredCompanies.length,
            itemBuilder: (context, index) {
              final company = controller.featuredCompanies[index];
              return GestureDetector(
                onTap: () {
                  Get.to(MagazineProfileScreen(profileId: company.id));
                },
                child: Container(
                  width: 280,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(16),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: company.image,
                          height: 100,
                          width: double.infinity,
                          fit: BoxFit.fill,
                          placeholder: (context, url) => Container(
                            height: 100,
                            width: double.infinity,
                            color: Colors.grey.shade300,
                            // child: const Center(
                            //   child: CircularProgressIndicator(strokeWidth: 2),
                            // ),
                          ),
                          errorWidget: (context, url, error) {
                            return Container(
                              height: 100,
                              width: double.infinity,
                              color: Colors.grey.shade300,
                              child: const Icon(
                                Icons.business,
                                size: 50,
                                color: Colors.grey,
                              ),
                            );
                          },
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              company.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Nunito',
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              company.issue,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontFamily: 'Nunito',
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

Widget sectionHeader(
  String title,
  String action,
  IconData icon,
  VoidCallback onTap,
) {
  return GestureDetector(
    onTap: onTap,
    child: Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontFamily: "Cinzel",
            fontWeight: FontWeight.w900,
            letterSpacing: 1.3,
          ),
        ),

        const Spacer(),

        Text(
          action,
          style: TextStyle(
            fontSize: 11,
            fontFamily: 'Cinzel',
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryColor,
          ),
        ),

        const SizedBox(width: 2),
        Icon(
          Icons.chevron_right_rounded,
          size: 17,
          color: AppTheme.primaryColor,
        ),
      ],
    ),
  );
}

Widget redBadge(IconData icon, String text) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: AppTheme.primaryColor,
      borderRadius: BorderRadius.circular(7),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 13),

        const SizedBox(width: 5),
        Text(
          text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 9,
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w900,
            letterSpacing: .8,
          ),
        ),
      ],
    ),
  );
}

Widget circleAction(IconData icon) {
  return Container(
    height: 34,
    width: 34,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .92),
      shape: BoxShape.circle,
    ),
    child: Icon(icon, size: 17, color: Colors.black87),
  );
}

Widget networkImage(String url, {double? width, double? height}) {
  return CachedNetworkImage(
    imageUrl: url,
    width: width,
    height: height,
    fit: BoxFit.cover,
    filterQuality: FilterQuality.medium,

    placeholder: (context, url) {
      return Container(
        width: width,
        height: height,
        color: const Color(0xFFECECE8),
        child: Center(
          child: SizedBox(
            height: 20,
            width: 20,
            // child: CircularProgressIndicator(
            //   strokeWidth: 2,
            //   color: AppTheme.primaryColor,
            // ),
          ),
        ),
      );
    },

    errorWidget: (context, url, error) {
      return Container(
        width: width,
        height: height,
        color: const Color(0xFFE8E8E5),
        child: const Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: Color(0xFF999999),
            size: 28,
          ),
        ),
      );
    },
  );
}

Widget featuredNews(HomeController controller) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(20, 30, 20, 16),
    child: Column(
      children: [
        sectionHeader('Featured News', 'See all', Icons.article_outlined, () {
          Get.to(CategoryScreen(category: "featured-news"));
        }),
        const SizedBox(height: 5),
        ...controller.featuredNews.map(
          (item) => newsItem(
            image: item.image,
            title: item.headline,
            category: item.category,
            time: item.date,
            id: item.id,
          ),
        ),
      ],
    ),
  );
}

Widget recommendednews(HomeController controller) {
  return Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
    child: Column(
      children: [
        sectionHeader('Recommended News', 'See all', Icons.recommend, () {
          Get.to(CategoryScreen(category: "recom"));
        }),
        const SizedBox(height: 5),
        ...controller.recommendedNews.map(
          (item) => newsItem(
            image: item.image,
            title: item.headline,
            category: item.category,
            time: item.date,
            id: item.id,
          ),
        ),
      ],
    ),
  );
}

Widget buildHeader() {
  return SafeArea(
    bottom: false,
    child: Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [businessText(), fortuneText()],
                ),
              ),

              headerButton(Icons.search_rounded, (search) {}),
              // headerButton(Icons.search_rounded, () {}),
              const SizedBox(width: 8),
              // headerButton(Icons.notifications_none_rounded, () {}),
              // const SizedBox(width: 8),

              headerButton(Icons.public, (selectedRegion) {
                print("Selected Region: $selectedRegion");
              }),
              //   headerButton(Icons.public, () {}),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget businessText() {
  return Text(
    'BUSINESS',
    style: TextStyle(
      fontSize: 8,
      fontWeight: FontWeight.w900,
      letterSpacing: 2,
      color: Color(0xFF888888),
    ),
  );
}

Widget fortuneText() {
  return Text(
    'FORTUNE',
    style: TextStyle(
      color: Colors.red,
      fontSize: 19,
      fontFamily: "Nunito",
      fontWeight: FontWeight.w900,
      letterSpacing: .5,
    ),
  );
}

Widget headerButton(IconData icon, Function(String) onTap) {
  return CustomPopup(
    items: [
      'Asia',
      'Africa',
      'United Kingdom',
      'United States Of America',
      'Europe',
      'Australia',
      'Middle East',
    ],
    onSelected: onTap,
    child: Container(
      height: 40,
      width: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE6E6E6)),
      ),
      child: Icon(icon, size: 20, color: const Color(0xFF222222)),
    ),
  );
}

Widget buildStories(HomeController controller) {
  return Obx(() {
    if (controller.recentNews.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: sectionHeader(
                'Latest For You',
                '',
                Icons.animation_sharp,
                () {},
              ),
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 112,
              child: Shimmer.fromColors(
                baseColor: const Color(0xFFE5E5E5),
                highlightColor: const Color(0xFFF7F7F7),
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  scrollDirection: Axis.horizontal,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 5,
                  separatorBuilder: (_, _) => const SizedBox(width: 17),
                  itemBuilder: (context, index) {
                    return Column(
                      children: [
                        Container(
                          height: 75,
                          width: 75,
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: Container(
                            padding: const EdgeInsets.all(3),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: ClipOval(
                              child: Container(color: Colors.white),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 55,
                          height: 9,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(5),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: sectionHeader(
              'Latest For You',
              '',
              Icons.animation_sharp,
              () {
                Get.to(() => CategoryScreen(category: "latest"));
              },
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            height: 112,
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: controller.recentNews.length,
              separatorBuilder: (_, _) => const SizedBox(width: 17),
              itemBuilder: (context, index) {
                final newsItem = controller.recentNews[index];
                return InkWell(
                  onTap: () {
                    Get.to(
                      () => StoryViewScreen(
                        newsList: controller.recentNews,
                        initialIndex: index,
                      ),
                      transition: Transition.fadeIn,
                    );
                  },
                  child: Column(
                    children: [
                      Container(
                        height: 75,
                        width: 75,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.primaryColor,
                              AppTheme.primaryColor.withValues(alpha: .25),
                            ],
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.all(3),
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          child: ClipOval(
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppTheme.primaryColor.withValues(
                                  alpha: .05,
                                ),
                              ),
                              child: CachedNetworkImage(
                                imageUrl: newsItem.image,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(
                                  // child: CircularProgressIndicator(
                                  //   strokeWidth: 2,
                                  // ),
                                ),
                                errorWidget: (context, url, error) =>
                                    const Icon(
                                      Icons.article,
                                      size: 24,
                                      color: Colors.grey,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 75,
                        child: Text(
                          newsItem.headline,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 10,
                            fontFamily: "Nunito",
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF555555),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  });
}

Widget technologyNews(HomeController controller) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: sectionHeader(
            'Technology News',
            'View All',
            Icons.military_tech_outlined,
            () {
              Get.to(CategoryScreen(category: "technology"));
            },
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          height: 270,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: controller.technologyNews.length,
            itemBuilder: (BuildContext context, int index) {
              final technologyNews = controller.technologyNews[index];
              return GestureDetector(
                onTap: () {
                  Get.to(ArticleDetailScreen(id: technologyNews.id));
                },
                child: Container(
                  width: 280,
                  margin: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.06),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(16),
                            ),
                            child: Image.network(
                              technologyNews.image,
                              height: 160,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  Container(
                                    height: 160,
                                    color: Colors.grey.shade300,
                                    child: const Icon(
                                      Icons.image,
                                      size: 50,
                                      color: Colors.grey,
                                    ),
                                  ),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                //  const Color(
                                //   0xFFFFD700,
                                // ), // Gold/Yellow badge
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.star_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    technologyNews.category,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontFamily: "Nunito",
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 0.5,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),

                      Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    technologyNews.headline,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontFamily: "Nunito",
                                      fontWeight: FontWeight.w600,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  technologyNews.date,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontFamily: "Nunito",
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),

                            Text(
                              technologyNews.content,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: "Nunito",
                                fontWeight: FontWeight.bold,
                                height: 1.3,
                                color: Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    ),
  );
}

Widget sponsoredNews(HomeController controller) {
  return Obx(
    () => Padding(
      padding: const EdgeInsets.symmetric(vertical: 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: sectionHeader('Sponsored News', 'View All', Icons.star, () {
              Get.to(() => CategoryScreen(category: "sponsored"));
            }),
          ),

          const SizedBox(height: 12),

          if (controller.isSponsoredNewsLoading.value)
            sponsoredNewsShimmerCards()
          else
            SizedBox(
              height: 270,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: controller.sponsoredNews.length,
                itemBuilder: (BuildContext context, int index) {
                  final sponsoredNews = controller.sponsoredNews[index];
                  return GestureDetector(
                    onTap: () {
                      Get.to(ArticleDetailScreen(id: sponsoredNews.id));
                    },
                    child: Container(
                      width: 280,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              sponsoredImage(sponsoredNews),
                              Positioned(
                                top: 12,
                                left: 12,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 14,
                                        color: Colors.white,
                                      ),
                                      const SizedBox(width: 4),
                                      sponsoredCategory(sponsoredNews),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),

                          Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    sponsoredHeadLine(sponsoredNews),
                                    const SizedBox(width: 6),
                                    sponsoredDate(sponsoredNews),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                sponsoredContent(sponsoredNews),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    ),
  );
}

Widget sponsoredImage(RecentNews sponsoredNews) {
  return ClipRRect(
    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
    child: CachedNetworkImage(
      imageUrl: sponsoredNews.image,
      fit: BoxFit.cover,
      // placeholder: (context, url) =>
      //     const Center(
      //       child: CircularProgressIndicator(strokeWidth: 2)),
      errorWidget: (context, url, error) =>
          const Icon(Icons.article, size: 24, color: Colors.grey),
    ),
  );
}

Widget sponsoredCategory(RecentNews sponsoredNews) {
  return Text(
    sponsoredNews.category,
    style: const TextStyle(
      fontSize: 10,
      fontFamily: "Nunito",
      fontWeight: FontWeight.w900,
      letterSpacing: 0.5,
      color: Colors.white,
    ),
  );
}

Widget sponsoredHeadLine(RecentNews sponsoredNews) {
  return Expanded(
    child: Text(
      sponsoredNews.headline,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12,
        fontFamily: "Nunito",
        fontWeight: FontWeight.w600,
        color: AppTheme.primaryColor,
      ),
    ),
  );
}

Widget sponsoredDate(RecentNews sponsoredNews) {
  return Text(
    sponsoredNews.date,
    style: TextStyle(
      fontSize: 11,
      fontFamily: "Nunito",
      color: Colors.grey.shade600,
    ),
  );
}

Widget sponsoredContent(RecentNews sponsoredNews) {
  final decodedContent =
      parse(sponsoredNews.content).documentElement?.text ?? '';

  return Text(
    decodedContent,
    maxLines: 2,
    overflow: TextOverflow.ellipsis,
    style: const TextStyle(
      fontSize: 14,
      fontFamily: "Nunito",
      fontWeight: FontWeight.bold,
      height: 1.3,
      color: Colors.black87,
    ),
  );
}
