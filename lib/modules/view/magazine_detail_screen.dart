import 'package:business_fortune/modules/controller/magazine_detail_controller.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class MagazineDetailsScreen extends StatefulWidget {
  final String profileId;
  const MagazineDetailsScreen({super.key, required this.profileId});
  @override
  State<MagazineDetailsScreen> createState() => _MagazineDetailsScreenState();
}

class _MagazineDetailsScreenState extends State<MagazineDetailsScreen> {
  late final MagazineDetailsController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.put(MagazineDetailsController());
    controller.fetchMagazineDetails(widget.profileId);
  }

  @override
  void dispose() {
    if (Get.isRegistered<MagazineDetailsController>()) {
      Get.delete<MagazineDetailsController>();
    }
    super.dispose();
  }

  String formatDate(String value) {
    try {
      return DateFormat('MMMM dd, yyyy').format(DateTime.parse(value));
    } catch (_) {
      return value;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppTheme.primaryColor,
        surfaceTintColor: Colors.white,
        centerTitle: true,
        leading: Navigator.canPop(context)
            ? IconButton(
                color: Colors.white,
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
              )
            : const SizedBox.shrink(),
        title: const Text(
          'Details',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Cinzel',
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.magazine.value == null) {
          return const Center(child: CircularProgressIndicator(strokeWidth: 2));
        }
        if (controller.errorMessage.value.isNotEmpty &&
            controller.magazine.value == null) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 56,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      controller.fetchMagazineDetails("");
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                  ),
                ],
              ),
            ),
          );
        }
        final article = controller.magazine.value;
        if (article == null) {
          return const Center(child: Text('No magazine details available.'));
        }
        return RefreshIndicator(
          onRefresh: () {
            return controller.fetchMagazineDetails("");
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: CachedNetworkImage(
                    imageUrl: article.image,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey.shade200,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        size: 48,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  const Icon(
                    Icons.menu_book_outlined,
                    size: 18,
                    color: Color(0xFFBA372A),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'MAGAZINE PROFILE',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: const Color(0xFFBA372A),
                      fontFamily: 'Nunito',
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                article.title,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                  fontFamily: 'Nunito',
                  color: const Color(0xFF202124),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  const CircleAvatar(
                    radius: 20,
                    backgroundColor: Color(0xFFEDE7E6),
                    child: Icon(Icons.person_outline, color: Color(0xFFBA372A)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.author.isEmpty
                              ? 'Editorial Team'
                              : article.author,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            fontFamily: 'Nunito',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          formatDate(article.date),
                          style: TextStyle(
                            fontFamily: 'Nunito',
                            color: Colors.grey.shade600,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.article_outlined, color: Colors.grey.shade600),
                ],
              ),
              const SizedBox(height: 22),
              const Divider(),
              const SizedBox(height: 12),
              HtmlWidget(
                article.content,
                textStyle: TextStyle(fontFamily: 'Nunito'),
                customStylesBuilder: (element) {
                  switch (element.localName) {
                    case 'body':
                      return {
                        'margin': '0',
                        'padding': '0',
                        'font-size': '16px',
                        'line-height': '1.7',
                        'color': '#424242',
                      };
                    case 'p':
                      return {'margin-bottom': '16px'};
                    case 'h1':
                      return {
                        'font-size': '26px',
                        'font-weight': 'bold',
                        'color': '#202124',
                      };
                    case 'h2':
                      return {
                        'font-size': '22px',
                        'font-weight': 'bold',
                        'color': '#202124',
                      };
                    case 'h3':
                      return {
                        'font-size': '19px',
                        'font-weight': 'bold',
                        'color': '#BA372A',
                      };
                    case 'a':
                      return {
                        'color': '#BA372A',
                        'text-decoration': 'underline',
                      };
                    case 'img':
                      return {'margin': '12px 0'};
                    default:
                      return null;
                  }
                },
              ),
              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 24),
            ],
          ),
        );
      }),
    );
  }
}
