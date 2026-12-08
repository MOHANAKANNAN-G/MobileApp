import 'package:business_fortune/models/client_speak_model.dart';
import 'package:business_fortune/modules/controller/home_controller.dart';
import 'package:business_fortune/modules/view/magazine_detail_screen.dart';
import 'package:business_fortune/routes/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ClientSpeakScreen extends StatefulWidget {
  final ScrollController scrollController;

  const ClientSpeakScreen({super.key, required this.scrollController});

  @override
  State<ClientSpeakScreen> createState() => _ClientSpeakScreenState();
}

class _ClientSpeakScreenState extends State<ClientSpeakScreen> {
  late HomeController controller;

  @override
  void initState() {
    super.initState();
    controller = Get.find<HomeController>();
    widget.scrollController.addListener(_scrollListener);
    if (controller.clientSpeak.isEmpty) {
      controller.getTestimonials();
    }
  }

  void _scrollListener() {
    final scrollController = widget.scrollController;
    if (!scrollController.hasClients) return;
    if (scrollController.position.pixels >=
        scrollController.position.maxScrollExtent - 300) {
      controller.getTestimonials(loadMore: true);
    }
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_scrollListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7F7),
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
          'Client Speak',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Cinzel',
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Obx(() {
        if (controller.isLoading.value && controller.clientSpeak.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.clientSpeak.isEmpty) {
          return Center(
            child: Text(
              'No client reviews available.',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 14,
                fontFamily: 'Nunito',
              ),
            ),
          );
        }

        return ListView(
          controller: widget.scrollController,
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 30),
          children: [
            Text(
              'What Our Clients Say',
              style: TextStyle(
                fontFamily: 'Cinzel',
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.grey.shade900,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              'Hear from businesses and professionals who have worked with us.',
              style: TextStyle(
                fontSize: 13,
                height: 1.4,
                fontFamily: 'Nunito',
                color: Colors.grey.shade600,
              ),
            ),

            const SizedBox(height: 22),

            const Text(
              'Client Reviews',
              style: TextStyle(
                fontFamily: 'Cinzel',
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.clientSpeak.length,
              itemBuilder: (context, index) {
                final client = controller.clientSpeak[index];
                return _clientCard(client, context);
              },
            ),

            if (controller.isLoading.value)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
              ),
          ],
        );
      }),
    );
  }

  Widget _clientCard(ClientSpeak client, BuildContext context) {
    return GestureDetector(
      onTap: () {
        Get.to(MagazineDetailsScreen(profileId: client.id));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _profileImage(context, client),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        client.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: 'Cinzel',
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        client.designation,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: 'Nunito',
                          fontSize: 11,
                          color: Colors.grey.shade600,
                        ),
                      ),

                      const SizedBox(height: 2),

                      Text(
                        client.company,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontFamily: 'Nunito',
                          fontWeight: FontWeight.w600,
                          color: AppTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.format_quote_rounded,
                  color: Colors.grey.shade300,
                  size: 28,
                ),

                const SizedBox(width: 6),

                Expanded(
                  child: Text(
                    client.comment,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.55,
                      fontFamily: 'Nunito',
                      color: Colors.grey.shade800,
                    ),
                  ),
                ),
              ],
            ),

            if (client.issueName.isNotEmpty) ...[
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  client.issueName,
                  style: TextStyle(
                    fontFamily: 'Nunito',
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _profileImage(BuildContext context, ClientSpeak client) {
    if (client.image.isEmpty) {
      return CircleAvatar(
        radius: 25,
        backgroundColor: AppTheme.primaryColor,
        child: Text(
          client.name.isNotEmpty
              ? client.name.substring(0, 1).toUpperCase()
              : '?',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          barrierColor: Colors.black87,
          builder: (context) {
            return Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.all(20),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  InteractiveViewer(
                    minScale: 0.5,
                    maxScale: 4.0,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: CachedNetworkImage(
                        imageUrl: client.image,
                        fit: BoxFit.contain,
                        placeholder: (context, url) {
                          return const SizedBox(
                            width: 250,
                            height: 250,
                            child: Center(
                              child: CircularProgressIndicator(
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                        errorWidget: (context, url, error) {
                          return Container(
                            width: 250,
                            height: 250,
                            color: Colors.grey.shade900,
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.broken_image_outlined,
                              color: Colors.white,
                              size: 50,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  Positioned(
                    top: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: const BoxDecoration(
                          color: Colors.black54,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
      child: CircleAvatar(
        radius: 25,
        backgroundColor: Colors.grey.shade200,
        backgroundImage: CachedNetworkImageProvider(client.image),
      ),
    );
  }
}
