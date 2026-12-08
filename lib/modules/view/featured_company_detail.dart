import 'package:business_fortune/modules/controller/magazine_profile_controller.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';

class MagazineProfileScreen extends StatelessWidget {
  final String profileId;

  MagazineProfileScreen({super.key, required this.profileId});

  late final MagazineProfileController controller = Get.put(
    MagazineProfileController(profileId: profileId),
    tag: profileId,
  );
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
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
          'Company Details',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Cinzel',
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: AppTheme.primaryColor,
              strokeWidth: 2,
            ),
          );
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(
                    controller.errorMessage.value,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: controller.fetchProfile,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final article = controller.profile.value;

        if (article == null) {
          return const Center(child: Text('No article found'));
        }

        return RefreshIndicator(
          onRefresh: controller.fetchProfile,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  article.image,
                  width: double.infinity,
                  height: 220,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 220,
                    color: Colors.grey.shade200,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      size: 48,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFBA372A).withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    article.type.toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFBA372A),
                      fontFamily: "Nunito",
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Text(
                article.title,
                style: const TextStyle(
                  fontSize: 26,
                  height: 1.3,
                  fontFamily: "Nunito",
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF202124),
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFEAEAEA),
                    child: Icon(Icons.person_outline, color: Colors.black54),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.author,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontFamily: "Nunito",
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          article.date,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 13,
                            fontFamily: "Nunito",
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),
              const Divider(),
              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: HtmlWidget(
                  article.content,
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontFamily: "Nunito",

                    height: 1.6,
                    color: Color(0xFF424242),
                  ),
                  customStylesBuilder: (element) {
                    switch (element.localName) {
                      case 'h3':
                        return {
                          'color': '#BA372A',
                          'font-size': '21px',
                          'font-weight': 'bold',
                        };
                      case 'h2':
                        return {
                          'font-size': '23px',
                          'font-weight': 'bold',
                          'color': '#202124',
                        };
                      case 'a':
                        return {
                          'color': '#BA372A',
                          'text-decoration': 'underline',
                        };
                      case 'p':
                        return {'margin-bottom': '16px'};
                      case 'img':
                        return {'max-width': '100%', 'height': 'auto'};
                      default:
                        return null;
                    }
                  },
                ),
              ),

              const SizedBox(height: 24),

              Center(
                child: Text(
                  'Published by BizFortune',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                    fontFamily: "Nunito",
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        );
      }),
    );
  }
}
