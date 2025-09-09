import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/emoji_provider.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:com.grozziie.printer/utility/extension.dart';
import 'package:com.grozziie.printer/utility/extension/extension.dart';
import 'package:com.grozziie.printer/utility/local_storage/local_data.dart';
import 'package:com.grozziie.printer/utility/shimmer_loading/shimmer_loading.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../../utility/constants/global_variable.dart';
import '../../../../../../utility/constants/icon_string.dart';
import '../../../../../../utility/default_sizes/sizes.dart';
import '../../../common_function/label_menu_button.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class MenuEmoji extends StatelessWidget {
  const MenuEmoji({super.key});

  @override
  Widget build(BuildContext context) {
    return LabelPrimaryMenu(
      menuPadding: EdgeInsets.all(0),
      scrollPhysics: NeverScrollableScrollPhysics(),
      rowHeaderList: [
        LabelMenuButton(
          imagePath: 'assets/icons/rotated_icon.png',
          title: AppLocalizations.of(context)!.rotate,
          onPressed: () => context.commonProvider.rotateFunction(emojiCodesContainerRotations, selectedEmojiIndex),
        ),
        LabelMenuButton(
          svgPath: DIcons.delete,
          // imagePath: 'assets/icons/delete_icon.png',
          title: AppLocalizations.of(context)!.delete,
          onPressed: () => context.emojiProvider.deleteEmojiItems(selectedEmojiIndex),
        ),
      ],
      menu: [
        /// emoji categories list
        SizedBox(
          height: 46.h,
          child: context.emojiProvider.isCategoriesLoading
              ? Center(child: CircularProgressIndicator())
              : ListView.builder(
                  itemCount: context.emojiProvider.emojiCategories.length,
                  scrollDirection: Axis.horizontal,
                  itemBuilder: (context, index) {
                    var categoryNameEn = context.emojiProvider.emojiCategories[index].en;
                    var categoryNameZh = context.emojiProvider.emojiCategories[index].zh;

                    String? categoryName = categoryNameEn;

                    //bool isSelected = context.emojiProvider.selectedCategory == categoryName;
                    return GestureDetector(
                      onTap: () async {
                        context.emojiProvider.getCategories(categoryName!);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Container(
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: context.emojiProvider.selectedCategory == categoryName
                                  ? BorderSide(
                                      color:
                                          context.emojiProvider.selectedCategory == categoryName ? DColors.primary : Colors.black,
                                      width: context.emojiProvider.selectedCategory == categoryName ? 3 : 1,
                                    )
                                  : BorderSide.none,
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            child: Center(
                              child: Text(
                                categoryNameZh ?? 'Unknown',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color:
                                      context.emojiProvider.selectedCategory == categoryName ? DColors.primary : Colors.black54,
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
              : GridView.builder(
                  padding: const EdgeInsets.all(10),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4, crossAxisSpacing: 10, mainAxisSpacing: 10),
                  itemCount: context.emojiProvider.emojiImages.length,
                  itemBuilder: (context, index) {
                    var imageUrl = context.emojiProvider.emojiImages[index].icon;
                    return InkWell(
                      onTap: () async {
                        Uint8List? downloadedImage = await context.emojiProvider.downloadImage(imageUrl);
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
                          errorWidget: (context, url, error) => Icon(Icons.error)),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
