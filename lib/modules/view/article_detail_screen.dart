import 'dart:typed_data';

import 'package:business_fortune/models/article_details_model.dart';
import 'package:business_fortune/modules/controller/article_detail_controller.dart';
import 'package:business_fortune/modules/view/author_screen.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:html/parser.dart' show parse;
import 'package:http/http.dart' as http;
import 'package:saver_gallery/saver_gallery.dart';
import 'package:share_plus/share_plus.dart';

class ArticleDetailScreen extends StatefulWidget {
  final String id;

  const ArticleDetailScreen({super.key, required this.id});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  late final ArticleController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.isRegistered<ArticleController>()
        ? Get.find<ArticleController>()
        : Get.put(ArticleController());
    _loadArticle();
  }

  @override
  void didUpdateWidget(covariant ArticleDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) {
      _loadArticle();
    }
  }

  void _loadArticle() {
    _controller.fetchArticle(widget.id);
  }

  Future<void> _shareArticle() async {
    final article = _controller.article.value;
    if (article == null) return;

    await Share.share(
      '${article.title}\n\n${_plainText(article.htmlContent)}',
      subject: article.title,
    );
  }

  Future<void> _downloadImage() async {
    final article = _controller.article.value;
    if (article == null || article.image.trim().isEmpty) return;

    try {
      final response = await http.get(Uri.parse(article.image));
      if (response.statusCode != 200) {
        _showSnackBar(
          title: 'Error',
          message: 'Failed to download image',
          position: SnackPosition.BOTTOM,
        );
        return;
      }

      final result = await SaverGallery.saveImage(
        Uint8List.fromList(response.bodyBytes),
        fileName: 'article_${DateTime.now().millisecondsSinceEpoch}.jpg',
        skipIfExists: false,
      );

      if (result.isSuccess) {
        _showSnackBar(
          title: 'Success',
          message: 'Image saved to Photo Library!',
          position: SnackPosition.BOTTOM,
        );
      } else {
        _showSnackBar(
          title: 'Error',
          message: 'Failed to save image',
          position: SnackPosition.BOTTOM,
        );
      }
    } catch (error) {
      _showSnackBar(
        title: 'Error',
        message: 'Save failed: $error',
        position: SnackPosition.BOTTOM,
      );
    }
  }

  void _showSnackBar({
    required String title,
    required String message,
    required SnackPosition position,
  }) {
    Get.snackbar(title, message, snackPosition: position);
  }

  String _plainText(String html) {
    return parse(html).documentElement?.text.trim() ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _ArticleAppBar(onShare: _shareArticle),
      body: Obx(() {
        if (_controller.isLoading.value) {
          return const _LoadingView();
        }

        if (_controller.errorMessage.value.isNotEmpty) {
          return _ErrorView(
            message: _controller.errorMessage.value,
            onRetry: _loadArticle,
          );
        }

        final article = _controller.article.value;
        if (article == null) {
          return const _NotFoundView();
        }

        return _ArticleContent(
          article: article,
          onDownloadImage: _downloadImage,
        );
      }),
    );
  }
}

class _ArticleAppBar extends StatelessWidget implements PreferredSizeWidget {
  final VoidCallback onShare;

  const _ArticleAppBar({required this.onShare});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 0,
      backgroundColor: AppTheme.primaryColor,
      surfaceTintColor: Colors.white,
      centerTitle: true,
      leading: Navigator.canPop(context)
          ? IconButton(
              color: Colors.white,
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            )
          : null,
      title: const Text(
        'Article Details',
        style: TextStyle(
          color: Colors.white,
          fontFamily: 'Cinzel',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.share, color: Colors.white),
          onPressed: onShare,
        ),
      ],
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator(strokeWidth: 2));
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
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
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

class _NotFoundView extends StatelessWidget {
  const _NotFoundView();

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Article not found'));
  }
}

class _ArticleContent extends StatelessWidget {
  final ArticleModel article;
  final VoidCallback onDownloadImage;

  const _ArticleContent({required this.article, required this.onDownloadImage});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _ArticleHero(imageUrl: article.image, onDownload: onDownloadImage),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ArticleHeader(article: article),
                const SizedBox(height: 24),
                const Divider(color: Color(0xFFEEEEEE)),
                const SizedBox(height: 12),
                _ArticleBody(htmlContent: article.htmlContent),
                const SizedBox(height: 30),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArticleHero extends StatelessWidget {
  final String imageUrl;
  final VoidCallback onDownload;

  const _ArticleHero({required this.imageUrl, required this.onDownload});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.network(
          imageUrl,
          width: double.infinity,
          height: 250,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: double.infinity,
              height: 250,
              color: Colors.grey.shade200,
              child: const Icon(
                Icons.image_not_supported_outlined,
                size: 50,
                color: Colors.grey,
              ),
            );
          },
        ),
        Positioned(
          top: 10,
          right: 10,
          child: CircleAvatar(
            backgroundColor: Colors.black.withAlpha(128),
            child: IconButton(
              icon: const Icon(Icons.download, color: Colors.white),
              onPressed: imageUrl.trim().isEmpty ? null : onDownload,
            ),
          ),
        ),
      ],
    );
  }
}

class _ArticleHeader extends StatelessWidget {
  final ArticleModel article;

  const _ArticleHeader({required this.article});

  @override
  Widget build(BuildContext context) {
    final authorName = article.author.trim();
    final normalizedAuthor = authorName.toLowerCase();
    final isAuthorClickable =
        normalizedAuthor != 'guest' &&
        normalizedAuthor != 'businessfortune team';
    final headline =
        parse(article.headline.isNotEmpty ? article.headline : article.title)
            .documentElement
            ?.text ??
        '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          article.category,
          style: const TextStyle(
            fontSize: 14,
            fontFamily: 'Nunito',
            fontWeight: FontWeight.w600,
            color: Color(0xFF2563EB),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          headline,
          style: const TextStyle(
            fontSize: 28,
            fontFamily: 'Nunito',
            fontWeight: FontWeight.bold,
            height: 1.3,
            color: Color(0xFF172033),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            const CircleAvatar(
              radius: 22,
              backgroundColor: Color(0xFFE8EEFF),
              child: Icon(Icons.person, color: Color(0xFF2563EB)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: isAuthorClickable
                        ? () => Get.to(() => AuthorScreen(author: authorName))
                        : null,
                    child: RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'By ',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey.shade600,
                              fontFamily: 'Nunito',
                            ),
                          ),
                          TextSpan(
                            text: authorName.capitalizeFirst ?? authorName,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isAuthorClickable
                                  ? Colors.blue
                                  : Colors.grey,
                              fontFamily: 'Nunito',
                              decoration: isAuthorClickable
                                  ? TextDecoration.underline
                                  : TextDecoration.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_outlined,
                        size: 13,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          article.date,
                          style: const TextStyle(
                            fontSize: 12,
                            fontFamily: 'Nunito',
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ArticleBody extends StatelessWidget {
  final String htmlContent;

  const _ArticleBody({required this.htmlContent});

  @override
  Widget build(BuildContext context) {
    return HtmlWidget(
      htmlContent,
      textStyle: const TextStyle(
        fontSize: 16,
        fontFamily: 'Nunito',
        height: 1.8,
        color: Color(0xFF344054),
      ),
      customStylesBuilder: (element) {
        switch (element.localName) {
          case 'h1':
          case 'h2':
          case 'h3':
            return {
              'color': '#172033',
              'font-size': '23px',
              'font-weight': 'bold',
              'margin-top': '20px',
              'margin-bottom': '12px',
            };
          case 'a':
            return {'color': '#2563EB', 'text-decoration': 'underline'};
          case 'blockquote':
            return {
              'background-color': '#F3F6FC',
              'border-left': '4px solid #2563EB',
              'padding': '16px',
            };
          default:
            return null;
        }
      },
    );
  }
}
