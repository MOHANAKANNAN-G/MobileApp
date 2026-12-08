import 'package:business_fortune/models/author_model.dart';
import 'package:business_fortune/modules/controller/author_controller.dart';
import 'package:business_fortune/modules/view/article_detail_screen.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AuthorScreen extends StatefulWidget {
  final String author;

  const AuthorScreen({super.key, required this.author});

  @override
  State<AuthorScreen> createState() => _AuthorScreenState();
}

class _AuthorScreenState extends State<AuthorScreen> {
  late AuthorController controller;

  static const Color primary = Color(0xFFE53935);
  static const Color background = Color(0xFFF6F7FB);
  static const Color muted = Color(0xFF777D87);

  @override
  void initState() {
    super.initState();

    controller = Get.isRegistered<AuthorController>()
        ? Get.find<AuthorController>()
        : Get.put(AuthorController());

    controller.fetchAuthor(true, widget.author);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Get.back();
          },
          icon: Icon(Icons.arrow_back_ios),
          color: Colors.white,
        ),
        backgroundColor: AppTheme.primaryColor,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: Text(
          'BizFortune',
          style: TextStyle(
            fontSize: 25,
            fontFamily: "Nunito",
            fontWeight: FontWeight.w900,
            color: Colors.white,
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: const Color(0xFFFFEFED),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.local_fire_department_rounded,
                  color: primary,
                  size: 18,
                ),
                const SizedBox(width: 4),
                Text(
                  'TRENDING',
                  style: TextStyle(
                    color: primary,
                    fontFamily: "Nunito",
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.author.value == null) {
          return const Center(
            child: CircularProgressIndicator(color: primary, strokeWidth: 2),
          );
        }
        if (controller.author.value == null) {
          return _errorView();
        }
        final author = controller.author.value!;
        return RefreshIndicator(
          color: primary,
          onRefresh: () => controller.fetchAuthor(true, widget.author),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              _sectionLabel('MEET THE WRITER'),
              const SizedBox(height: 12),
              _profileCard(author),
              const SizedBox(height: 28),
              Row(
                children: [
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: primary,
                    size: 25,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Trending Stories',
                      style: TextStyle(fontSize: 23, fontFamily: "Nunito"),
                    ),
                  ),
                  Text(
                    '${author.totalArticles} articles',
                    style: TextStyle(
                      color: muted,
                      fontFamily: "Nunito",
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (controller.articles.isEmpty)
                _emptyArticles()
              else ...[
                _featuredArticle(controller.articles.first),
                if (controller.articles.length > 1) ...[
                  const SizedBox(height: 24),
                  _sectionLabel('MORE STORIES'),
                  const SizedBox(height: 12),
                  ...controller.articles.skip(1).map(_articleCard),
                ],
              ],
              if (controller.isLoadingMore.value)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: primary,
                      strokeWidth: 2,
                    ),
                  ),
                )
              else if (controller.hasMore.value)
                SizedBox(
                  height: 50,
                  child: OutlinedButton(
                    onPressed: controller.loadMore,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primary,
                      side: const BorderSide(color: primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      'Load More Stories',
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: "Nunito",
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              if (controller.errorMessage.value.isNotEmpty &&
                  controller.articles.isNotEmpty)
                TextButton(
                  onPressed: controller.loadMore,
                  child: Text(
                    'Retry loading stories',
                    style: TextStyle(color: primary, fontFamily: "Nunito"),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        color: muted,
        fontSize: 11,
        fontFamily: "Nunito",
        fontWeight: FontWeight.w900,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _profileCard(AuthorModel author) {
    final about = author.about
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\\r\\n'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEAECF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 76,
                height: 76,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFE3DF), Color(0xFFFFF3E8)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  author.name.isNotEmpty ? author.name[0].toUpperCase() : 'A',
                  style: TextStyle(
                    color: primary,
                    fontSize: 34,
                    fontFamily: "Nunito",
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      author.name,
                      style: TextStyle(fontSize: 21, fontFamily: "Nunito"),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      author.designation,
                      style: TextStyle(
                        color: primary,
                        fontSize: 13,
                        fontFamily: "Nunito",
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Content Contributor',
                      style: TextStyle(
                        color: muted,
                        fontFamily: "Nunito",
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Divider(height: 1),
          const SizedBox(height: 16),
          _sectionLabel('ABOUT THE AUTHOR'),
          const SizedBox(height: 8),
          Text(
            about,
            style: TextStyle(
              fontSize: 14,
              height: 1.7,
              fontFamily: "Nunito",
              color: const Color(0xFF626975),
            ),
          ),
        ],
      ),
    );
  }

  Widget _featuredArticle(ArticleModel article) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEAECF0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: _articleImage(article.image),
              ),
              Positioned(
                top: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'TOP STORY',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontFamily: "Nunito",
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _categoryChip(article.category),
                const SizedBox(height: 12),
                Text(
                  article.headline,
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.35,
                    fontFamily: "Nunito",
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: muted,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      article.date,
                      style: TextStyle(
                        color: muted,
                        fontSize: 12,
                        fontFamily: "Nunito",
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _articleCard(ArticleModel article) {
    return GestureDetector(
      onTap: () {
        Get.to(ArticleDetailScreen(id: article.id));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFEAECF0)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 112,
                height: 112,
                child: _articleImage(article.image),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _categoryChip(article.category),
                  const SizedBox(height: 8),
                  Text(
                    article.headline,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 15,
                      fontFamily: "Nunito",
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    article.date,
                    style: TextStyle(
                      fontSize: 11,
                      color: muted,
                      fontFamily: "Nunito",
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _articleImage(String url) {
    return Image.network(
      url,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        color: const Color(0xFFEAECF0),
        alignment: Alignment.center,
        child: const Icon(
          Icons.image_not_supported_outlined,
          color: muted,
          size: 32,
        ),
      ),
    );
  }

  Widget _categoryChip(String category) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEFED),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        category.replaceAll('-', ' ').toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: primary,
          fontSize: 9,
          fontFamily: "Nunito",
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  Widget _emptyArticles() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 36),
      child: Center(
        child: Text(
          'No stories available right now.',
          style: TextStyle(color: muted, fontFamily: "Nunito"),
        ),
      ),
    );
  }

  Widget _errorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded, size: 48, color: muted),
            const SizedBox(height: 12),
            Text(
              controller.errorMessage.value.isEmpty
                  ? 'No author data available'
                  : controller.errorMessage.value,
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontFamily: "Nunito"),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => controller.fetchAuthor(true, widget.author),
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
              child: Text(
                'Try Again',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontFamily: "Nunito",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
