import 'package:business_fortune/common/shimmer.dart';
import 'package:business_fortune/models/recent_news_model.dart';
import 'package:business_fortune/modules/controller/home_controller.dart';
import 'package:business_fortune/modules/view/article_detail_screen.dart';
import 'package:business_fortune/modules/view/category_list.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:business_fortune/widgets/home_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SwipeNewsPage extends StatefulWidget {
  final bool isFromTopNews;

  const SwipeNewsPage({super.key, this.isFromTopNews = true});

  @override
  State<SwipeNewsPage> createState() => _SwipeNewsPageState();
}

class _SwipeNewsPageState extends State<SwipeNewsPage> {
  final CardSwiperController _swiperController = CardSwiperController();
  final HomeController controller = Get.find<HomeController>();

  @override
  void dispose() {
    _swiperController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: sectionHeader(
              widget.isFromTopNews ? 'Top News' : 'Business News',
              'View All',
              Icons.adjust_rounded,
              () {
                Get.to(
                  () => CategoryScreen(
                    category: widget.isFromTopNews ? 'top' : 'business',
                  ),
                );
              },
            ),
          ),

          Obx(() {
            final newsList = widget.isFromTopNews
                ? controller.topNews
                : controller.businessNews;

            if (newsList.isEmpty) {
              return SizedBox(height: 310, child: sponsoredNewsShimmerCards());
            }

            return Obx(
              () => SizedBox(
                height: 310,
                child: CardSwiper(
                  key: ValueKey('${widget.isFromTopNews}_${newsList.length}'),
                  undoDirection: UndoDirection.left,
                  controller: _swiperController,
                  cardsCount: newsList.length,
                  numberOfCardsDisplayed: newsList.length < 3
                      ? newsList.length
                      : 4,
                  backCardOffset: const Offset(0, 32),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  onSwipe: (prevIdx, currIdx, direction) =>
                      _onSwipe(prevIdx, currIdx, direction, newsList),
                  cardBuilder: (context, index, percentX, percentY) {
                    return _buildNewsCard(newsList[index]);
                  },
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  bool _onSwipe(
    int previousIndex,
    int? currentIndex,
    CardSwiperDirection direction,
    List<RecentNews> newsList,
  ) {
    final article = newsList[previousIndex];
    return true;
  }

  Widget _buildNewsCard(RecentNews article) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.white30.withValues(alpha: 0.5),
            blurRadius: 16,
            spreadRadius: 2,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: GestureDetector(
        onTap: () {
          Get.to(ArticleDetailScreen(id: article.id));
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned.fill(
                child: CachedNetworkImage(
                  imageUrl: article.image,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(
                    //   child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  errorWidget: (context, url, error) =>
                      const Icon(Icons.article, size: 24, color: Colors.grey),
                ),
              ),
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.1),
                        Colors.transparent.withValues(alpha: 0.85),
                        Colors.black,
                      ],
                      stops: const [0.0, 0.4, 0.75, 1.0],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        article.category.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontFamily: "Nunito",
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        article.date,
                        style: const TextStyle(
                          fontFamily: "Nunito",
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Positioned(
                bottom: 24,
                left: 20,
                right: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      article.headline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: "Nunito",
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      article.content,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: "Nunito",
                        color: Colors.grey.shade300,
                        fontSize: 13,
                        height: 1.4,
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
  }
}
