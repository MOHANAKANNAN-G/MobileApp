import 'dart:io';
import 'dart:typed_data';

import 'package:business_fortune/modules/controller/article_detail_controller.dart';
import 'package:business_fortune/modules/view/author_screen.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:html/parser.dart' show parse;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:saver_gallery/saver_gallery.dart';

class ArticleDetailScreen extends StatefulWidget {
  final String id;

  const ArticleDetailScreen({super.key, required this.id});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  late final ArticleController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(ArticleController());
    controller.fetchArticle(widget.id);
  }

  Future<void> shareArticle() async {
    final data = controller.article.value;
    if (data == null) return;
    await Share.share(
      '${data.title}\n\n${data.htmlContent}',
      subject: data.title,
    );
  }

  Future<void> downloadArticle() async {
    final data = controller.article.value;
    if (data == null) return;

    try {
      final directory = await getApplicationDocumentsDirectory();
      final file = File(
        '${directory.path}/article_${DateTime.now().millisecondsSinceEpoch}.txt',
      );

      await file.writeAsString('${data.title}\n\n${data.htmlContent}');

      Get.snackbar(
        'Success',
        'Article downloaded successfully',
        snackPosition: SnackPosition.TOP,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'Article download failed',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> downloadImage() async {
    final data = controller.article.value;
    if (data == null || data.image.isEmpty) return;

    try {
      final response = await http.get(Uri.parse(data.image));
      if (response.statusCode == 200) {
        final Uint8List bytes = Uint8List.fromList(response.bodyBytes);

        final result = await SaverGallery.saveImage(
          bytes,
          fileName: 'article_${DateTime.now().millisecondsSinceEpoch}.jpg',
          skipIfExists: false,
        );

        if (result.isSuccess) {
          Get.snackbar(
            'Success',
            'Image saved to Photo Library!',
            snackPosition: SnackPosition.BOTTOM,
          );
        } else {
          Get.snackbar(
            'Error',
            'Failed to save image',
            snackPosition: SnackPosition.BOTTOM,
          );
        }
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Save failed: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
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
            : const SizedBox.shrink(),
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
            onPressed: shareArticle,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => controller.fetchArticle(widget.id),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final data = controller.article.value;
        if (data == null) {
          return const Center(child: Text('Article not found'));
        }

        final authorName = data.author.trim();
        final isClickable =
            authorName.toLowerCase() != 'guest' &&
            authorName.toLowerCase() != 'businessfortune team';

        return SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Image.network(
                    data.image,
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
                        onPressed: downloadImage,
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.category,
                      style: const TextStyle(
                        fontSize: 14,
                        fontFamily: "Nunito",
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2563EB),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      parse(
                            data.headline.isNotEmpty
                                ? data.headline
                                : data.title,
                          ).documentElement?.text ??
                          '',
                      style: const TextStyle(
                        fontSize: 28,
                        fontFamily: "Nunito",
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
                                onTap: isClickable
                                    ? () {
                                        Get.to(
                                          () =>
                                              AuthorScreen(author: authorName),
                                        );
                                      }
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
                                        text:
                                            authorName.capitalizeFirst ??
                                            authorName,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: isClickable
                                              ? Colors.blue
                                              : Colors.grey,
                                          fontFamily: 'Nunito',
                                          decoration: isClickable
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
                                      data.date,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontFamily: "Nunito",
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
                    const SizedBox(height: 24),
                    const Divider(color: Color(0xFFEEEEEE)),
                    const SizedBox(height: 12),
                    HtmlWidget(
                      data.htmlContent,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontFamily: "Nunito",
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
                            return {
                              'color': '#2563EB',
                              'text-decoration': 'underline',
                            };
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
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
