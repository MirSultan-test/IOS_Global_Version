import 'dart:async';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:chewie/chewie.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/shop/provider/cart_provider.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../chat_final/chat_screen.dart';
import '../checkout/checkout_screen_from_details.dart';
import 'model/color_image_model.dart';
import 'model/product_model.dart';
import 'model/ratting_model.dart';
import 'provider/product_provider.dart';
import '../utility/constants.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ProductDetails extends StatefulWidget {
  ProductModel product;

  ProductDetails({Key? key, required this.product}) : super(key: key);

  static const routeName = '/productDetailsScreen';

  @override
  State<ProductDetails> createState() => _ProductDetailsState();
}

class _ProductDetailsState extends State<ProductDetails>
    with TickerProviderStateMixin {
  final List<ProductReview> reviews = [
    ProductReview(
      customerName: "John Doe",
      rating: 4.5,
      comment: "Great product! I love it.",
    ),
    ProductReview(
      customerName: "Jane Smith",
      rating: 5.0,
      comment: "Excellent quality and fast delivery.",
    ),
    ProductReview(
      customerName: "Alice Johnson",
      rating: 3.0,
      comment: "It's okay, but could be better.",
    ),
    ProductReview(
      customerName: "Bob Wilson",
      rating: 4.0,
      comment: "Good value for the price.",
    ),
  ];
  Future<void> getDataFromServer(BuildContext context) async {
    context.read<ProductProvider>().getImageLinks(widget.product);
    context.read<ProductProvider>().getDescriptionImageLinks(widget.product);
    context.read<ProductProvider>().getProductDetailsSlider(widget.product);
    context.read<CartProvider>().items;
    await context.read<ProductProvider>().getColorImageLinks(
        widget.product.id!, widget.product.imgPath!.split('/')[4]);
  }

  final CarouselController _carouselController = CarouselController();
  VideoPlayerController? _currentVideoController;
  ChewieController? _currentChewieController;
  TabController? _tabController;
  AnimationController? bottomController;

  int selectedColorIndex = 0;
  int qty = 1;
  bool isInCart = false;

  @override
  void initState() {
    getDataFromServer(context).then((value) {
      _tabController = TabController(
          length: context.read<ProductProvider>().colorImageModel.length,
          vsync: this);
      bottomController = BottomSheet.createAnimationController(this);
      bottomController?.duration = const Duration(seconds: 1);
    });

    super.initState();
  }

  void updateProductPrice(int index) {
    setState(() {
      selectedColorIndex = index;
    });
  }

  @override
  void dispose() {
    _currentChewieController?.dispose();
    _currentVideoController?.dispose();
    _tabController?.dispose();
    bottomController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cartProvider = context.watch<CartProvider>();
    final productProvider = context.read<ProductProvider>();

    // Add this code where you check isInCart
    if (productProvider.colorImageModel.isNotEmpty) {
      final selectedProduct =
          productProvider.colorImageModel[selectedColorIndex];

      isInCart = cartProvider.items.any((cartItem) =>
          cartItem.product.colorImage == selectedProduct.colorImage);
    }

    return Scaffold(
      appBar: appBarWithCart(widget.product.modelNumber.toString(), context),
      body: SingleChildScrollView(
        child: Column(
          children: [
            CarouselSlider.builder(
              carouselController: _carouselController,
              itemCount:
                  context.read<ProductProvider>().detailsPageSliderImage.length,
              itemBuilder: (BuildContext context, int index, int realIndex) {
                final url = context
                    .read<ProductProvider>()
                    .detailsPageSliderImage[index];
                if (isVideo(url)) {
                  _currentVideoController =
                      VideoPlayerController.networkUrl(Uri.parse(url));
                  _currentChewieController = ChewieController(
                    videoPlayerController: _currentVideoController!,
                    autoPlay: false,
                    looping: false,
                    placeholder: Container(
                      padding: REdgeInsets.all(10),
                      child: CachedNetworkImage(
                        imageUrl: context
                            .read<ProductProvider>()
                            .detailsPageSliderImage[2],
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                        fit: BoxFit.cover,
                      ),
                    ),
                  );
                  _carouselController.stopAutoPlay();

                  // Add a listener to resume autoplay when the video is paused
                  _currentVideoController!.addListener(() {
                    if (_currentVideoController!.value.isPlaying ||
                        _currentVideoController!.value.isBuffering ||
                        _currentVideoController!.value.isLooping) {
                      _carouselController.stopAutoPlay();
                    } else {
                      _carouselController.startAutoPlay();
                    }
                  });

                  // Customize the background color of the video
                  final videoWithBackground = Container(
                    color: Colors.white, // Set the background color here
                    child: Chewie(controller: _currentChewieController!),
                  );
                  return videoWithBackground;
                } else {
                  // Resume autoplay when an image is displayed
                  _currentVideoController?.pause();
                  _carouselController.startAutoPlay();
                  return CachedNetworkImage(
                    imageUrl: url,
                    placeholder: (context, url) => const SizedBox(
                      width: 24,
                      height: 24,
                      child: Align(
                        alignment: Alignment.center,
                        child: CircularProgressIndicator(),
                      ),
                    ),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                    fit: BoxFit.cover,
                  );
                }
              },
              options: CarouselOptions(
                height: 300.0,
                autoPlay: true,
                enlargeCenterPage: true,
                aspectRatio: 2.0,
                onPageChanged: (index, reason) {
                  // Resume autoplay when the page changes (image or video)
                  _carouselController.startAutoPlay();
                },
                disableCenter: true,
                scrollDirection: Axis.horizontal,
                autoPlayCurve: Curves.fastOutSlowIn,
                autoPlayAnimationDuration: const Duration(milliseconds: 1000),
              ),
            ),
            Padding(
              padding: REdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10.h),
                  Text(
                    '${AppLocalizations.of(context)!.model} : ${widget.product.modelNumber}',
                    style: txtNoticeStyle,
                  ),
                  SizedBox(height: 10.h),
                  context.read<ProductProvider>().colorImageModel.isNotEmpty
                      ? Text(
                          '${AppLocalizations.of(context)!.price} : ${AppLocalizations.of(context)!.currency}${context.read<ProductProvider>().colorImageModel[selectedColorIndex].colorProductPrice}',
                          style: txtBigStyle,
                        )
                      : Text(
                          '${AppLocalizations.of(context)!.price} : ${AppLocalizations.of(context)!.currency}${widget.product.productPrice}',
                          style: txtBigStyle,
                        ),
                  SizedBox(
                    height: 10.h,
                  ),
                  Text(
                    'Stock Q : ${widget.product.stockQuantity}',
                    style: txtNoticeStyle,
                  ),
                  SizedBox(height: 10.h),
                  Text(
                    '${AppLocalizations.of(context)!.colorFamily}(${context.read<ProductProvider>().colorImageModel.length})',
                    style: txtHeadlineStyle,
                  ),
                  SizedBox(height: 8.h),
                  Column(
                    children: [
                      context
                              .watch<ProductProvider>()
                              .colorImageModel
                              .isNotEmpty
                          ? TabBar(
                              controller: _tabController,
                              isScrollable: true,
                              indicator: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: Theme.of(context).primaryColor,
                                  width: 2.0,
                                ),
                              ),
                              labelPadding: EdgeInsets.zero,
                              indicatorPadding: EdgeInsets.zero,
                              tabs: context
                                  .read<ProductProvider>()
                                  .colorImageModel
                                  .map((colorImageLink) {
                                return Tab(
                                  child: GestureDetector(
                                    onTap: () {
                                      // Switch to the corresponding tab
                                      _tabController?.animateTo(
                                        context
                                            .read<ProductProvider>()
                                            .colorImageModel
                                            .indexOf(colorImageLink),
                                      );
                                      updateProductPrice(context
                                          .read<ProductProvider>()
                                          .colorImageModel
                                          .indexOf(colorImageLink));

                                      _showColorDetailsDialog(
                                          context,
                                          context
                                              .read<ProductProvider>()
                                              .colorImageModel);
                                    },
                                    child: Padding(
                                        padding: const EdgeInsets.all(4.0),
                                        child: CachedNetworkImage(
                                          imageUrl:
                                              "https://grozziieget.zjweiting.com:8033/tht/colorImages/${colorImageLink.colorImage!}",
                                          placeholder: (context, url) =>
                                              const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: Align(
                                              alignment: Alignment.center,
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          ),
                                          errorWidget: (context, url, error) =>
                                              const Icon(Icons.error),
                                        )),
                                  ),
                                );
                              }).toList(),
                            )
                          : Center(
                              child: Text(
                                  AppLocalizations.of(context)!.noColorImage)),
                    ],
                  ),
                  SizedBox(
                    height: 8.h,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.quantity,
                        style: txtHeadlineStyle,
                      ),
                      const SizedBox(
                        width: 10,
                      ),
                      Row(
                        children: [
                          InkWell(
                            onTap: () {
                              decrementQuantity();
                            },
                            child: const SizedBox(
                                height: 24,
                                width: 24,
                                child: Icon(
                                  Icons.remove_circle_outline,
                                  //color: Color(0xffC3C3C3),
                                )),
                          ),
                          Container(
                              margin:
                                  const EdgeInsets.only(left: 10, right: 10),
                              child: Text(
                                qty.toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                  color: Color(0xff888888),
                                ),
                              )),
                          InkWell(
                            onTap: () {
                              incrementQuantity();
                            },
                            child: SizedBox(
                                height: 24.h,
                                width: 24.h,
                                child: const Icon(
                                  Icons.add_circle_outline,
                                  //color: Colors.red,
                                )),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 10.h,
                  ),
                  Text(
                    AppLocalizations.of(context)!.productDescription,
                    style: txtHeadlineStyle,
                  ),
                  SizedBox(
                    height: 10.h,
                  ),
                  Text(
                    '''${widget.product.productDescription}''',
                    textAlign: TextAlign.justify,
                    style: const TextStyle(
                      color: Colors.black87,
                    ),
                  ),
                  SizedBox(
                    height: 10.h,
                  ),
                  ListView.builder(
                    itemCount: context
                        .read<ProductProvider>()
                        .descriptionImageLinks
                        .length,
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      List<String>? imageLinks = context
                          .read<ProductProvider>()
                          .getDescriptionImageLinks(widget.product);
                      return AspectRatio(
                        aspectRatio:
                            1.0, // Replace with your actual image aspect ratio
                        child: Container(
                          width: double.infinity,
                          padding: REdgeInsets.all(5),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: CachedNetworkImage(
                            imageUrl: imageLinks![index],
                            placeholder: (context, url) => const SizedBox(
                              width: 24,
                              height: 24,
                              child: Align(
                                alignment: Alignment.center,
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            errorWidget: (context, url, error) =>
                                const Icon(Icons.error),
                            fit: BoxFit.cover,
                          ),
                        ),
                      );
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.productReview,
                        style: txtHeadlineStyle,
                      ),
                      TextButton(
                        onPressed: () {},
                        child: Text(
                          AppLocalizations.of(context)!.seeAll,
                          style: TextStyle(
                              color: Theme.of(context)
                                  .primaryColor
                                  .withOpacity(0.7)),
                        ),
                      ),
                    ],
                  ),
                  ListView.builder(
                    itemCount: reviews.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      final review = reviews[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(review.customerName),
                            RatingBar.builder(
                              initialRating: review.rating,
                              minRating: 1,
                              direction: Axis.horizontal,
                              allowHalfRating: true,
                              itemCount: 5,
                              itemSize: 20,
                              itemBuilder: (context, _) => const Icon(
                                Icons.star,
                                color: Colors.amber,
                              ),
                              onRatingUpdate: (rating) {
                                // Handle rating update if needed
                              },
                            ),
                          ],
                        ),
                        subtitle: Text(review.comment),
                      );
                    },
                  ),
                  SizedBox(height: 70.h)
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade300,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(20.0),
            bottomRight: Radius.circular(20.0),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.5),
              spreadRadius: 2,
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        width: double.infinity,
        height: 80.0, // Set a fixed height for the FAB container
        child: Row(
          mainAxisAlignment:
              MainAxisAlignment.start, // Adjust the alignment as needed
          children: [
            Expanded(
                flex: 2,
                child: IconButton(
                    onPressed: () {
                      Navigator.pushNamed(context, ChatScreen.routeName);
                    },
                    icon: const Icon(
                      Icons.chat,
                      size: 38,
                    ))),
            Expanded(
              flex: 4,
              child: ElevatedButton(
                onPressed: () {
                  Toaster.basic("This Service Is Not Available .......");
                  // Navigator.pushNamed(
                  //   context,
                  //   CheckoutScreenFromDetails.routeName,
                  //   arguments: {
                  //     'product': context
                  //         .read<ProductProvider>()
                  //         .colorImageModel[selectedColorIndex],
                  //     'qty': qty,
                  //   },
                  // );
                },
                style:
                    ElevatedButton.styleFrom(padding: const EdgeInsets.all(18)
                        // Button padding
                        ),
                child: Text(
                  AppLocalizations.of(context)!.buyNow,
                  maxLines: 1,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(
              width: 5,
            ),
            Expanded(
              flex: 4,
              child: ElevatedButton(
                onPressed: () {
                  if (isInCart) {
                    // If the item is already in the cart, remove it
                    cartProvider.removeItem(context
                        .read<ProductProvider>()
                        .colorImageModel[selectedColorIndex]);
                  } else {
                    // If not in the cart, add it
                    cartProvider.addItem(
                        context
                            .read<ProductProvider>()
                            .colorImageModel[selectedColorIndex],
                        qty);
                  }
                },
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: isInCart ? Colors.red : Colors.white,
                  padding: const EdgeInsets.all(18),
                ),
                child: Text(
                  isInCart
                      ? AppLocalizations.of(context)!.removeCart
                      : AppLocalizations.of(context)!.addCart,
                  style: TextStyle(
                    color: isInCart
                        ? Colors.white
                        : Theme.of(context).primaryColor,
                  ),
                  maxLines: 1,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  bool isVideo(String url) {
    return url.endsWith(
        '.mp4'); // You can adjust this condition based on your URL structure
  }

  Future<void> _showColorDetailsDialog(
      BuildContext context, List<ColorImageModel> colorImageModel) async {
    showModalBottomSheet(
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.0))),
      context: context,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return FractionallySizedBox(
          heightFactor: 0.8,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Align(
                    alignment: Alignment.topRight,
                    child: IconButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        icon: const Icon(Icons.cancel_outlined))),
                ListTile(
                  leading: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppLocalizations.of(context)!.productName,
                          style: txtProductHeadlineStyle),
                      Text(
                        context
                            .read<ProductProvider>()
                            .colorImageModel[selectedColorIndex]
                            .modelNumber!,
                        style: txtProductFocusStyle,
                      )
                    ],
                  ),
                  trailing: Column(
                    children: [
                      Text(AppLocalizations.of(context)!.price),
                      Text(
                        '${AppLocalizations.of(context)!.currency}${context.read<ProductProvider>().colorImageModel[selectedColorIndex].colorProductPrice!}',
                        style: txtBigStyle,
                      ),
                    ],
                  ),
                ),
                ListTile(
                  leading: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.colorFamily,
                        style: txtProductHeadlineStyle,
                      ),
                      Text(
                        context
                            .read<ProductProvider>()
                            .colorImageModel[selectedColorIndex]
                            .colorName!,
                        style: txtProductFocusStyle,
                      )
                    ],
                  ),
                ),
                ListTile(
                  leading: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.type,
                        style: txtProductHeadlineStyle,
                      ),
                      Text(
                        context
                            .read<ProductProvider>()
                            .colorImageModel[selectedColorIndex]
                            .typeName!,
                        style: txtProductFocusStyle,
                      )
                    ],
                  ),
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                  child: Text(
                    AppLocalizations.of(context)!.description,
                    style: txtProductFocusStyle,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Text(
                    '''${widget.product.productDescription}''',
                    textAlign: TextAlign.justify,
                    style: txtProductHeadlineStyle,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(15.0),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10.0),
                      child: InteractiveViewer(
                          child: CachedNetworkImage(
                        imageUrl:
                            "https://grozziieget.zjweiting.com:8033/tht/colorImages/${context.read<ProductProvider>().colorImageModel[selectedColorIndex].colorImage!}",
                        placeholder: (context, url) => const SizedBox(
                          width: 24,
                          height: 24,
                          child: Align(
                            alignment: Alignment.center,
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) =>
                            const Icon(Icons.error),
                        fit: BoxFit.cover,
                      )),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void incrementQuantity() {
    setState(() {
      qty = qty + 1;
    });
  }

  void decrementQuantity() {
    if (qty > 1) {
      setState(() {
        qty = qty - 1;
      });
    }
  }
}
