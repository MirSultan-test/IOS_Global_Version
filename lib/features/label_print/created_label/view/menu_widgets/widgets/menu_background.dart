import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../../../../../utility/constants/colors.dart';
import '../../../common_function/label_primary_menu.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/utility/extension/provider_extension.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../../authentication/signing/provider/signing_provider.dart';
import 'package:com.grozziie.printer/utility/shimmer_loading/shimmer_loading.dart';

String selectBackgroundTab = "";

class MenuBackgroundImage extends StatefulWidget {
  const MenuBackgroundImage({super.key});

  @override
  State<MenuBackgroundImage> createState() => _MenuBackgroundImageState();
}

class _MenuBackgroundImageState extends State<MenuBackgroundImage> with TickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return isAdmin
        ? LabelPrimaryMenu(
            thumbAlwaysVisible: false,
            rowHeaderList: [
              SizedBox(
                width: 200,
                child: TabBar(
                  controller: _tabController,
                  labelColor: DColors.primary,
                  unselectedLabelColor: Colors.black54,
                  indicatorColor: DColors.primary,
                  tabs: const [
                    Tab(text: 'Public'),
                    Tab(text: 'Admin'),
                  ],
                ),
              ),
            ],
            scrollPhysics: NeverScrollableScrollPhysics(),
            menu: [
              SizedBox(
                height: 0.5.sh,
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    /// PUBLIC TAB
                    Column(
                      children: [
                        // Categories Horizontal List
                        SizedBox(
                          height: 46.h,
                          child: context.backImagesProvider.isBackCategoriesLoading
                              ? const Center(child: CircularProgressIndicator())
                              : ListView.builder(
                                  itemCount: context.backImagesProvider.backCategories.length,
                                  scrollDirection: Axis.horizontal,
                                  itemBuilder: (context, index) {
                                    var categoryName =
                                        context.backImagesProvider.backCategories[index].allBackgroundCategoris;
                                    return GestureDetector(
                                      onTap: () async {
                                        context.backImagesProvider.getCategories(categoryName!);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border(
                                              bottom: context.backImagesProvider.selectedBackCategory == categoryName
                                                  ? BorderSide(color: DColors.primary, width: 3)
                                                  : BorderSide.none,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                            child: Center(
                                              child: Text(
                                                categoryName ?? 'Unknown',
                                                style: TextStyle(
                                                  color: context.backImagesProvider.selectedBackCategory == categoryName
                                                      ? DColors.primary
                                                      : Colors.black54,
                                                  fontWeight:
                                                      context.backImagesProvider.selectedBackCategory == categoryName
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
                        const SizedBox(height: 8),

                        // GridView of Images
                        SizedBox(
                          height: 0.22.sh,
                          child: context.backImagesProvider.isBackImagesLoading
                              ? ShimmerLoading(height: 0.2.sh)
                              : GridView.builder(
                                  padding: EdgeInsets.only(bottom: 300),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                  ),
                                  itemCount: context.backImagesProvider.backImages.length,
                                  itemBuilder: (context, index) {
                                    var imageUrl = context.backImagesProvider.backImages[index].image;
                                    var width = context.backImagesProvider.backImages[index].width;
                                    var height = context.backImagesProvider.backImages[index].height;

                                    return InkWell(
                                      onTap: () async {
                                        context.backImagesProvider.setPaperSet(width!, height!);
                                        await context.backImagesProvider
                                            .setBackgroundImagesWidget(context, imageUrl, width, height);
                                      },
                                      child: Column(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              border: Border.all(color: DColors.primary),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: CachedNetworkImage(
                                              height: 86.h,
                                              imageUrl: imageUrl!,
                                              placeholder: (context, url) => Shimmer.fromColors(
                                                baseColor: Colors.grey[300]!,
                                                highlightColor: Colors.grey[100]!,
                                                child: Container(height: 40, color: Colors.white),
                                              ),
                                              errorWidget: (context, url, error) => const Icon(Icons.error),
                                            ),
                                          ),
                                          Text('Size: $width * $height'),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),

                    /// ADMIN TAB
                    Column(
                      children: [
                        // Categories Horizontal List
                        SizedBox(
                          height: 46.h,
                          child: context.backImagesProvider.isBackCategoriesLoading
                              ? const Center(child: CircularProgressIndicator())
                              : ListView.builder(
                                  itemCount: context.backImagesProvider.adminCategories.length,
                                  scrollDirection: Axis.horizontal,
                                  itemBuilder: (context, index) {
                                    var categoryName =
                                        context.backImagesProvider.adminCategories[index].allBackgroundCategoris;
                                    return GestureDetector(
                                      onTap: () async {
                                        context.backImagesProvider.getAdminCategories(categoryName!);
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            border: Border(
                                              bottom: context.backImagesProvider.selectedBackCategory == categoryName
                                                  ? BorderSide(color: DColors.primary, width: 3)
                                                  : BorderSide.none,
                                            ),
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                            child: Center(
                                              child: Text(
                                                categoryName ?? 'Unknown',
                                                style: TextStyle(
                                                  color: context.backImagesProvider.selectedBackCategory == categoryName
                                                      ? DColors.primary
                                                      : Colors.black54,
                                                  fontWeight:
                                                      context.backImagesProvider.selectedBackCategory == categoryName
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
                        const SizedBox(height: 8),

                        // GridView of Images
                        SizedBox(
                          height: 0.22.sh,
                          child: context.backImagesProvider.isBackImagesLoading
                              ? ShimmerLoading(height: 0.2.sh)
                              : GridView.builder(
                                  padding: EdgeInsets.only(bottom: 300),
                                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 10,
                                    mainAxisSpacing: 10,
                                  ),
                                  itemCount: context.backImagesProvider.adminBackImages.length,
                                  itemBuilder: (context, index) {
                                    var imageUrl = context.backImagesProvider.adminBackImages[index].image;
                                    var width = context.backImagesProvider.adminBackImages[index].width;
                                    var height = context.backImagesProvider.adminBackImages[index].height;

                                    return InkWell(
                                      onTap: () async {
                                        selectBackgroundTab = "AdminTab";
                                        context.backImagesProvider.setPaperSet(width!, height!);
                                        await context.backImagesProvider
                                            .setBackgroundImagesWidget(context, imageUrl, width, height);
                                      },
                                      child: Column(
                                        children: [
                                          Container(
                                            decoration: BoxDecoration(
                                              border: Border.all(color: DColors.primary),
                                              borderRadius: BorderRadius.circular(12),
                                            ),
                                            child: CachedNetworkImage(
                                              imageUrl: imageUrl!,
                                              height: 86.h,
                                              placeholder: (context, url) => Shimmer.fromColors(
                                                baseColor: Colors.grey[300]!,
                                                highlightColor: Colors.grey[100]!,
                                                child: Container(height: 40, color: Colors.white),
                                              ),
                                              errorWidget: (context, url, error) => const Icon(Icons.error),
                                            ),
                                          ),
                                          Text('Size: $width * $height'),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          )
        : LabelPrimaryMenu(
            thumbAlwaysVisible: false,
            scrollPhysics: NeverScrollableScrollPhysics(),
            menu: [
              /// background categories list
              SizedBox(
                height: 46.h,
                child: context.backImagesProvider.isBackCategoriesLoading
                    ? Center(child: CircularProgressIndicator())
                    : ListView.builder(
                        itemCount: context.backImagesProvider.backCategories.length,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          var categoryName = context.backImagesProvider.backCategories[index].allBackgroundCategoris;
                          return GestureDetector(
                            onTap: () async {
                              context.backImagesProvider.getCategories(categoryName!);
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border(
                                    bottom: context.backImagesProvider.selectedBackCategory == categoryName
                                        ? BorderSide(
                                            color: context.backImagesProvider.selectedBackCategory == categoryName
                                                ? DColors.primary
                                                : Colors.black,
                                            width:
                                                context.backImagesProvider.selectedBackCategory == categoryName ? 3 : 1,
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
                                        color: context.backImagesProvider.selectedBackCategory == categoryName
                                            ? DColors.primary
                                            : Colors.black54,
                                        fontWeight: context.backImagesProvider.selectedBackCategory == categoryName
                                            ? FontWeight.bold
                                            : FontWeight.normal),
                                  )),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              /// background images list
              SizedBox(
                height: 0.24.sh,
                child: context.backImagesProvider.isBackImagesLoading
                    ? ShimmerLoading(height: 0.2.sh)
                    : GridView.builder(
                        padding: EdgeInsets.only(bottom: 100),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                        ),
                        itemCount: context.backImagesProvider.backImages.length,
                        itemBuilder: (context, index) {
                          var imageUrl = context.backImagesProvider.backImages[index].image;
                          var width = context.backImagesProvider.backImages[index].width;
                          var height = context.backImagesProvider.backImages[index].height;
                          return InkWell(
                            onTap: () async {
                              context.backImagesProvider.setPaperSet(width!, height!);
                              await context.backImagesProvider
                                  .setBackgroundImagesWidget(context, imageUrl, width, height);
                            },
                            child: Column(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(color: DColors.primary),
                                    borderRadius: const BorderRadius.all(Radius.circular(6)),
                                  ),
                                  child: CachedNetworkImage(
                                      imageUrl: imageUrl!,
                                      height: 86.h,
                                      placeholder: (context, url) => Shimmer.fromColors(
                                            baseColor: Colors.grey[300]!,
                                            highlightColor: Colors.grey[100]!,
                                            child: Container(height: 40, width: double.infinity, color: Colors.white),
                                          ),
                                      errorWidget: (context, url, error) => Icon(Icons.error)),
                                ),
                                Text('Size: $width * $height'),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
  }
}
