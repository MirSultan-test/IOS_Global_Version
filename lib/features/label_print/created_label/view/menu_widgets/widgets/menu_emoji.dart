import 'package:shimmer/shimmer.dart';
import 'package:flutter/material.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:com.grozziie.printer/utility/shimmer_loading/shimmer_loading.dart';

class MenuEmoji extends StatefulWidget {
  const MenuEmoji({super.key});

  @override
  State<MenuEmoji> createState() => _MenuEmojiState();
}

class _MenuEmojiState extends State<MenuEmoji> {
  final ScrollController _emojiScrollController = ScrollController();

  @override
  void dispose() {
    _emojiScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      scrollPhysics: const NeverScrollableScrollPhysics(),
      thumbAlwaysVisible: false,
      menu: [
        /// emoji categories list
        SizedBox(
          height: 36.h,
          child: context.emojiProvider.isCategoriesLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: context.emojiProvider.emojiCategories.length,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    var categoryNameEn = context.emojiProvider.emojiCategories[index].en;
                    String? categoryName = categoryNameEn;
                    return GestureDetector(
                      onTap: () async {
                        context.emojiProvider.getCategories(categoryName!);
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: context.emojiProvider.selectedCategory == categoryName
                                  ? BorderSide(
                                      color: DColors.primary,
                                      width: 3,
                                    )
                                  : BorderSide.none,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            child: Center(
                              child: Text(
                                categoryName ?? 'Unknown',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: context.emojiProvider.selectedCategory == categoryName
                                      ? DColors.primary
                                      : Colors.black54,
                                  fontWeight: context.emojiProvider.selectedCategory == categoryName
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),

        /// emoji images list
        SizedBox(
          height: 0.2.sh,
          child: context.emojiProvider.isImagesLoading
              ? ShimmerLoading(height: 0.2.sh)
              : Scrollbar(
                  controller: _emojiScrollController,
                  thumbVisibility: true,
                  child: GridView.builder(
                    controller: _emojiScrollController,
                    padding: const EdgeInsets.only(right: 4, bottom: 80),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: context.emojiProvider.emojiImages.length,
                    itemBuilder: (context, index) {
                      final imageUrl = context.emojiProvider.emojiImages[index].icon;
                      return InkWell(
                        onTap: () async {
                          final downloadedImage = await context.emojiProvider.downloadImage(imageUrl);
                          if (downloadedImage != null) {
                            context.emojiProvider.setEmojiWidget(true, downloadedImage);
                          } else {
                            debugPrint('Failed to download the image.');
                          }
                        },
                        child: CachedNetworkImage(
                          imageUrl: imageUrl!,
                          placeholder: (context, url) => Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              height: 40,
                              width: double.infinity,
                              color: Colors.white,
                            ),
                          ),
                          errorWidget: (context, url, error) => const Icon(Icons.error),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
