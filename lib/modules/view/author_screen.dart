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
  static const _primary = Color(0xFFE53935);
  static const _background = Color(0xFFF6F7FB);
  static const _muted = Color(0xFF777D87);

  late final AuthorController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<AuthorController>()
        ? Get.find<AuthorController>()
        : Get.put(AuthorController());
    _loadAuthor();
  }

  @override
  void didUpdateWidget(covariant AuthorScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.author != widget.author) {
      _loadAuthor();
    }
  }

  void _loadAuthor() {
    _controller.fetchAuthor(true, widget.author);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: const _AuthorAppBar(),
      body: Obx(() {
        if (_controller.isLoading.value && _controller.author.value == null) {
          return const _LoadingView(primary: _primary);
        }

        final author = _controller.author.value;
        if (author == null) {
          return _ErrorView(
            message: _controller.errorMessage.value,
            onRetry: _loadAuthor,
            primary: _primary,
            muted: _muted,
          );
        }

        return RefreshIndicator(
          color: _primary,
          onRefresh: () => _controller.fetchAuthor(true, widget.author),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              const _SectionLabel(label: 'MEET THE WRITER', muted: _muted),
              const SizedBox(height: 12),
              _ProfileCard(author: author, primary: _primary, muted: _muted),
              const SizedBox(height: 28),
              _StoriesHeader(
                totalArticles: author.totalArticles,
                primary: _primary,
                muted: _muted,
              ),
              const SizedBox(height: 16),
              _StoriesList(
                articles: _controller.articles,
                isLoadingMore: _controller.isLoadingMore.value,
                hasMore: _controller.hasMore.value,
                errorMessage: _controller.errorMessage.value,
                primary: _primary,
                muted: _muted,
                onLoadMore: _controller.loadMore,
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _AuthorAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _AuthorAppBar();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      leading: IconButton(
        onPressed: Get.back,
        icon: const Icon(Icons.arrow_back_ios),
        color: Colors.white,
      ),
      backgroundColor: AppTheme.primaryColor,
      surfaceTintColor: Colors.white,
      elevation: 0,
      title: const Text(
        'BizFortune',
        style: TextStyle(
          fontSize: 25,
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
      actions: const [_TrendingBadge(primary: Color(0xFFE53935))],
    );
  }
}

class _TrendingBadge extends StatelessWidget {
  final Color primary;

  const _TrendingBadge({required this.primary});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEFED),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.local_fire_department_rounded, color: primary, size: 18),
          const SizedBox(width: 4),
          Text(
            'TRENDING',
            style: TextStyle(
              color: primary,
              fontFamily: 'Nunito',
              fontWeight: FontWeight.w900,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _LoadingView extends StatelessWidget {
  final Color primary;

  const _LoadingView({required this.primary});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator(color: primary, strokeWidth: 2),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  final Color primary;
  final Color muted;

  const _ErrorView({
    required this.message,
    required this.onRetry,
    required this.primary,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.cloud_off_rounded, size: 48, color: muted),
            const SizedBox(height: 12),
            Text(
              message.isEmpty ? 'No author data available' : message,
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontFamily: 'Nunito'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Try Again',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontFamily: 'Nunito',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final Color muted;

  const _SectionLabel({required this.label, required this.muted});

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        color: muted,
        fontSize: 11,
        fontFamily: 'Nunito',
        fontWeight: FontWeight.w900,
        letterSpacing: 1.5,
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final AuthorModel author;
  final Color primary;
  final Color muted;

  const _ProfileCard({
    required this.author,
    required this.primary,
    required this.muted,
  });

  String get _about {
    return author.about
        .replaceAll(RegExp(r'<[^>]*>'), ' ')
        .replaceAll(RegExp(r'\\r\\n'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  @override
  Widget build(BuildContext context) {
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
                    fontFamily: 'Nunito',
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
                      style: const TextStyle(
                        fontSize: 21,
                        fontFamily: 'Nunito',
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      author.designation,
                      style: TextStyle(
                        color: primary,
                        fontSize: 13,
                        fontFamily: 'Nunito',
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Content Contributor',
                      style: TextStyle(
                        color: muted,
                        fontFamily: 'Nunito',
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
          _SectionLabel(label: 'ABOUT THE AUTHOR', muted: muted),
          const SizedBox(height: 8),
          Text(
            _about,
            style: const TextStyle(
              fontSize: 14,
              height: 1.7,
              fontFamily: 'Nunito',
              color: Color(0xFF626975),
            ),
          ),
        ],
      ),
    );
  }
}

class _StoriesHeader extends StatelessWidget {
  final int totalArticles;
  final Color primary;
  final Color muted;

  const _StoriesHeader({
    required this.totalArticles,
    required this.primary,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.local_fire_department_rounded, color: primary, size: 25),
        const SizedBox(width: 6),
        const Expanded(
          child: Text(
            'Trending Stories',
            style: TextStyle(fontSize: 23, fontFamily: 'Nunito'),
          ),
        ),
        Text(
          '$totalArticles articles',
          style: TextStyle(color: muted, fontFamily: 'Nunito', fontSize: 12),
        ),
      ],
    );
  }
}

class _StoriesList extends StatelessWidget {
  final List<ArticleModel> articles;
  final bool isLoadingMore;
  final bool hasMore;
  final String errorMessage;
  final Color primary;
  final Color muted;
  final VoidCallback onLoadMore;

  const _StoriesList({
    required this.articles,
    required this.isLoadingMore,
    required this.hasMore,
    required this.errorMessage,
    required this.primary,
    required this.muted,
    required this.onLoadMore,
  });

  @override
  Widget build(BuildContext context) {
    if (articles.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(
          child: Text(
            'No stories available right now.',
            style: TextStyle(color: Color(0xFF777D87), fontFamily: 'Nunito'),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _FeaturedArticle(
          article: articles.first,
          primary: primary,
          muted: muted,
        ),
        if (articles.length > 1) ...[
          const SizedBox(height: 24),
          _SectionLabel(label: 'MORE STORIES', muted: muted),
          const SizedBox(height: 12),
          ...articles
              .skip(1)
              .map(
                (article) => _ArticleCard(
                  article: article,
                  primary: primary,
                  muted: muted,
                ),
              ),
        ],
        if (isLoadingMore)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: CircularProgressIndicator(color: primary, strokeWidth: 2),
            ),
          )
        else if (hasMore)
          SizedBox(
            height: 50,
            child: OutlinedButton(
              onPressed: onLoadMore,
              style: OutlinedButton.styleFrom(
                foregroundColor: primary,
                side: BorderSide(color: primary),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Load More Stories',
                style: TextStyle(
                  fontSize: 15,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
        if (errorMessage.isNotEmpty)
          TextButton(
            onPressed: onLoadMore,
            child: Text(
              'Retry loading stories',
              style: TextStyle(color: primary, fontFamily: 'Nunito'),
            ),
          ),
      ],
    );
  }
}

class _FeaturedArticle extends StatelessWidget {
  final ArticleModel article;
  final Color primary;
  final Color muted;

  const _FeaturedArticle({
    required this.article,
    required this.primary,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => ArticleDetailScreen(id: article.id)),
      child: Container(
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
                  child: _ArticleImage(url: article.image, muted: muted),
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
                    child: const Text(
                      'TOP STORY',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontFamily: 'Nunito',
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
                  _CategoryChip(category: article.category, primary: primary),
                  const SizedBox(height: 12),
                  Text(
                    article.headline,
                    style: const TextStyle(
                      fontSize: 20,
                      height: 1.35,
                      fontFamily: 'Nunito',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Icon(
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
                          fontFamily: 'Nunito',
                        ),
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

class _ArticleCard extends StatelessWidget {
  final ArticleModel article;
  final Color primary;
  final Color muted;

  const _ArticleCard({
    required this.article,
    required this.primary,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Get.to(() => ArticleDetailScreen(id: article.id)),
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
                child: _ArticleImage(url: article.image, muted: muted),
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CategoryChip(category: article.category, primary: primary),
                  const SizedBox(height: 8),
                  Text(
                    article.headline,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontFamily: 'Nunito',
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    article.date,
                    style: TextStyle(
                      fontSize: 11,
                      color: muted,
                      fontFamily: 'Nunito',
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
}

class _ArticleImage extends StatelessWidget {
  final String url;
  final Color muted;

  const _ArticleImage({required this.url, required this.muted});

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(
        color: const Color(0xFFEAECF0),
        alignment: Alignment.center,
        child: Icon(Icons.image_not_supported_outlined, color: muted, size: 32),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String category;
  final Color primary;

  const _CategoryChip({required this.category, required this.primary});

  @override
  Widget build(BuildContext context) {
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
          fontFamily: 'Nunito',
          fontWeight: FontWeight.w900,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}
