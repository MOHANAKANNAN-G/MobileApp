import 'package:business_fortune/models/subcategory_model.dart';
import 'package:business_fortune/modules/controller/subcategory_controller.dart';
import 'package:business_fortune/modules/view/article_detail_screen.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';

class SubcategoryScreen extends StatefulWidget {
  const SubcategoryScreen({super.key, required this.slug});

  final String slug;

  @override
  State<SubcategoryScreen> createState() => _SubcategoryScreenState();
}

class _SubcategoryScreenState extends State<SubcategoryScreen> {
  late final String controllerTag;
  late final SubcategoryController controller;
  @override
  void initState() {
    super.initState();
    controllerTag = 'subcategory_${widget.slug}';
    controller = Get.put(
      SubcategoryController(slug: widget.slug),
      tag: controllerTag,
    );
  }

  @override
  void dispose() {
    Get.delete<SubcategoryController>(tag: controllerTag);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        leading: IconButton(
          onPressed: Get.back,
          icon: const Icon(Icons.arrow_back_ios),
          color: Colors.white,
        ),
        backgroundColor: AppTheme.primaryColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          widget.slug.capitalizeFirst.toString(),
          style: const TextStyle(
            fontSize: 20,
            fontFamily: 'Cinzel',
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.newsList.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppTheme.primaryColor,
              strokeWidth: 2,
            ),
          );
        }

        if (controller.errorMessage.value.isNotEmpty &&
            controller.newsList.isEmpty) {
          return _buildError();
        }

        if (controller.newsList.isEmpty) {
          return RefreshIndicator(
            onRefresh: controller.refreshNews,
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 180),
                Icon(Icons.article_outlined, size: 48, color: Colors.grey),
                SizedBox(height: 12),
                Center(child: Text('No news found')),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: controller.refreshNews,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount:
                controller.newsList.length +
                (controller.currentPage.value < controller.totalPages.value
                    ? 1
                    : 0),
            itemBuilder: (context, index) {
              if (index == controller.newsList.length) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Center(
                    child: controller.isLoadingMore.value
                        ? const CircularProgressIndicator()
                        : OutlinedButton(
                            onPressed: controller.loadMore,
                            child: const Text('Load more'),
                          ),
                  ),
                );
              }
              return SubcategoryNewsCard(news: controller.newsList[index]);
            },
          ),
        );
      }),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(controller.errorMessage.value, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: controller.refreshNews,
              child: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }
}

class SubcategoryNewsCard extends StatelessWidget {
  const SubcategoryNewsCard({super.key, required this.news});

  final NewsModel news;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: Colors.white,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE5EAF2)),
      ),
      child: InkWell(
        onTap: () {
          Get.to(ArticleDetailScreen(id: news.id));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: CachedNetworkImage(
                imageUrl: news.image.replaceAll(' ', '%20'),
                fit: BoxFit.cover,
                width: double.infinity,
                placeholder: (context, url) => Container(
                  color: const Color(0xFFE8ECF4),
                  child: const Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
                errorWidget: (_, _, _) => Container(
                  color: const Color(0xFFE8ECF4),
                  child: const Icon(
                    Icons.image_not_supported_outlined,
                    size: 42,
                    color: Colors.grey,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF0FF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          news.category,
                          style: const TextStyle(
                            color: Color(0xFF2457D6),
                            fontSize: 11,
                            fontFamily: 'Nunito',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          news.date,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            fontFamily: 'Nunito',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    news.headline,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      height: 1.4,
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172033),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.person_outline,
                        size: 17,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          news.author.capitalizeFirst.toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 12,
                            fontFamily: 'Nunito',
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: Color(0xFF2457D6),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
