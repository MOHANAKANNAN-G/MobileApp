import 'package:cached_network_image/cached_network_image.dart';
import 'package:business_fortune/models/recent_news_model.dart';
import 'package:business_fortune/modules/controller/article_list_controller.dart';
import 'package:business_fortune/modules/view/article_detail_screen.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CategoryScreen extends StatefulWidget {
  final String category;

  const CategoryScreen({super.key, required this.category});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late final NewsController _controller;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void didUpdateWidget(covariant CategoryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.category != widget.category) {
      _initializeController();
    }
  }

  void _initializeController() {
    if (Get.isRegistered<NewsController>() &&
        Get.find<NewsController>().category == widget.category) {
      _controller = Get.find<NewsController>();
      return;
    }

    if (Get.isRegistered<NewsController>()) {
      Get.delete<NewsController>();
    }
    _controller = Get.put(NewsController(category: widget.category));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      appBar: _CategoryAppBar(category: widget.category),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SearchField(
              controller: _searchController,
              onChanged: _controller.search,
              onClear: () {
                _searchController.clear();
                _controller.search('');
              },
              searchQuery: _controller.searchQuery,
            ),
            _ArticleCountHeader(controller: _controller),
            const SizedBox(height: 12),
            Expanded(child: _ArticleList(controller: _controller)),
            Obx(
              () =>
                  _controller.isLoading.value && _controller.articles.isNotEmpty
                  ? const LinearProgressIndicator()
                  : const SizedBox.shrink(),
            ),
            _PaginationBar(controller: _controller),
          ],
        ),
      ),
    );
  }
}

class _CategoryAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String category;

  const _CategoryAppBar({required this.category});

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
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      title: Text(
        category.capitalizeFirst.toString(),
        style: const TextStyle(
          fontSize: 20,
          fontFamily: 'Cinzel',
          fontWeight: FontWeight.w900,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final RxString searchQuery;

  const _SearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.searchQuery,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        decoration: InputDecoration(
          hintText: 'Search articles...',
          hintStyle: const TextStyle(
            color: Color(0xFF9999A8),
            fontFamily: 'Nunito',
          ),
          prefixIcon: const Icon(Icons.search_rounded),
          suffixIcon: Obx(
            () => searchQuery.value.isNotEmpty
                ? IconButton(onPressed: onClear, icon: const Icon(Icons.close))
                : const SizedBox.shrink(),
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _ArticleCountHeader extends StatelessWidget {
  final NewsController controller;

  const _ArticleCountHeader({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Obx(
        () => Row(
          children: [
            const Expanded(
              child: Text(
                'Latest For You',
                style: TextStyle(
                  fontSize: 19,
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF202033),
                ),
              ),
            ),
            Text(
              '${controller.filteredArticles.length} items',
              style: const TextStyle(
                fontSize: 13,
                fontFamily: 'Nunito',
                color: Color(0xFF77778A),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArticleList extends StatelessWidget {
  final NewsController controller;

  const _ArticleList({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (controller.isLoading.value && controller.articles.isEmpty) {
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      }

      if (controller.errorMessage.value.isNotEmpty &&
          controller.articles.isEmpty) {
        return _ErrorView(
          message: controller.errorMessage.value,
          onRetry: controller.fetchNews,
        );
      }

      final items = controller.filteredArticles;
      return RefreshIndicator(
        onRefresh: controller.refreshNews,
        child: items.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  SizedBox(
                    height: 300,
                    child: Center(
                      child: Text(
                        controller.articles.isEmpty
                            ? 'No articles available'
                            : 'No matching articles found',
                        style: const TextStyle(fontFamily: 'Nunito'),
                      ),
                    ),
                  ),
                ],
              )
            : ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                itemCount: items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 14),
                itemBuilder: (context, index) {
                  final article = items[index];
                  return NewsCard(
                    article: article,
                    onTap: () =>
                        Get.to(() => ArticleDetailScreen(id: article.id)),
                  );
                },
              ),
      );
    });
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wifi_off_rounded, size: 45, color: Colors.grey),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
          ],
        ),
      ),
    );
  }
}

class _PaginationBar extends StatelessWidget {
  final NewsController controller;

  const _PaginationBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentPage = controller.currentPage.value;
      final totalPages = controller.totalPages.value;
      final loading = controller.isLoading.value;

      if (totalPages <= 1) {
        return const SizedBox.shrink();
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFEEEEF3))),
        ),
        child: Row(
          children: [
            OutlinedButton(
              onPressed: currentPage > 1 && !loading
                  ? controller.previousPage
                  : null,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.chevron_left_rounded),
                  Text('Previous', style: TextStyle(fontFamily: 'Nunito')),
                ],
              ),
            ),
            const Spacer(),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$currentPage / $totalPages',
                  style: const TextStyle(
                    fontSize: 15,
                    fontFamily: 'Nunito',
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${controller.totalArticles.value} articles',
                  style: const TextStyle(
                    fontSize: 10,
                    fontFamily: 'Nunito',
                    color: Color(0xFF77778A),
                  ),
                ),
              ],
            ),
            const Spacer(),
            OutlinedButton(
              onPressed: currentPage < totalPages && !loading
                  ? controller.nextPage
                  : null,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Next', style: TextStyle(fontFamily: 'Nunito')),
                  Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ],
        ),
      );
    });
  }
}

class NewsCard extends StatelessWidget {
  final RecentNews article;
  final VoidCallback onTap;

  const NewsCard({super.key, required this.article, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: _ArticleImage(
                  url: article.image,
                  width: 108,
                  height: 112,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (article.category.trim().isNotEmpty)
                      _CategoryChip(category: article.category),
                    const SizedBox(height: 9),
                    Text(
                      article.headline.isEmpty
                          ? 'Untitled article'
                          : article.headline,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontFamily: 'Nunito',
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF202033),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      article.content,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontFamily: 'Nunito',
                        height: 1.45,
                        color: Color(0xFF77778A),
                      ),
                    ),
                    if (article.date.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        article.date,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          fontFamily: 'Nunito',
                          color: Color(0xFF9999A8),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 4),
              const Icon(Icons.chevron_right_rounded, color: Color(0xFF9999A8)),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String category;

  const _CategoryChip({required this.category});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0xFFE2DEFF),
        borderRadius: BorderRadius.circular(7),
      ),
      child: Text(
        category.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 9,
          fontFamily: 'Nunito',
          fontWeight: FontWeight.bold,
          letterSpacing: 0.7,
          color: Color(0xFF343448),
        ),
      ),
    );
  }
}

class _ArticleImage extends StatelessWidget {
  final String url;
  final double width;
  final double height;

  const _ArticleImage({
    required this.url,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return _ImagePlaceholder(width: width, height: height);
    }

    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: BoxFit.cover,
      placeholder: (_, _) => SizedBox(
        width: width,
        height: height,
        child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      ),
      errorWidget: (_, _, _) => _ImagePlaceholder(width: width, height: height),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  final double width;
  final double height;

  const _ImagePlaceholder({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: const Color(0xFFF0F0F5),
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: Colors.grey,
        size: 30,
      ),
    );
  }
}
