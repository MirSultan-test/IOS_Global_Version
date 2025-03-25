import 'package:cached_network_image/cached_network_image.dart';
import 'package:card_swiper/card_swiper.dart';
import 'package:com.grozziie.printer/utility/url_lancher.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/shop/model/product_model.dart';

import '../shop/web_view_screen.dart';

// App icons.
String facebookIcon = "assets/icons/facebook.svg";
String appleIcon = "assets/icons/apple.svg";
String googleIcon = "assets/icons/google.svg";
String searchIcon = "assets/icons/search.svg";
String voiceIcon = "assets/icons/voice.svg";

//App Colors.
const Color primaryBlue = Color(0xff004368);
const Color kGray = Color(0xff767676);
const Color primaryBlack = Color(0xff484848);
const Color kWhiteColor = Colors.white;
Color kTextColor = const Color(0xff000000).withOpacity(0.6);

// app Images
const String sPlashBackground = "assets/images/splash.jpg";
const String sBackground = "assets/images/background.jpg";

const String loginBackground = "assets/images/login_background_icon.jpg";
const String loginAppIcon = "assets/icons/app_icon.png";
const String appIcon = "assets/icons/app_icon.png";
const String shopImage = "assets/icons/shop_image.png";

// app fonts.
String pBold = "Poppins_Bold";
String pLight = "Poppins_Light";
String pMedium = "Poppins_Medium";
String pRegular = "Poppins_Regular";
String pSemiBold = "Poppins_SemiBold";

// fonts Declare
TextStyle titleLarge = TextStyle(
  fontFamily: pSemiBold,
  fontWeight: FontWeight.w700,
  fontSize: ScreenUtil().setSp(35),
  color: kTextColor,
);

TextStyle bodyMedium = TextStyle(
  fontFamily: pBold,
  fontWeight: FontWeight.w700,
  color: kTextColor,
  fontSize: ScreenUtil().setSp(22),
  letterSpacing: -0.26,
);

TextStyle bodySmall = TextStyle(
  fontFamily: pLight,
  letterSpacing: -0.23,
  fontSize: ScreenUtil().setSp(15),
  color: kTextColor,
);

class InputEditText extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final bool isPass;
  final TextInputType textInputType;
  final Widget? prefix;
  final Widget? suffix;
  final String? Function(String?)? validator;

  const InputEditText({
    Key? key,
    required this.controller,
    required this.hintText,
    this.isPass = false,
    required this.textInputType,
    this.prefix,
    this.suffix,
    this.validator,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 45.h,
      width: 318.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(8.r)),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          if (prefix != null) prefix!,
          Expanded(
            child: TextFormField(
              controller: controller,
              decoration: InputDecoration(
                contentPadding: REdgeInsets.all(10),
                border: InputBorder.none,
                hintText: hintText,
                hintStyle: bodySmall,



              ),
              keyboardType: textInputType,
              obscureText: isPass,
              validator: validator,

            ),
          ),
          if (suffix != null) suffix!,
        ],
      ),
    );
  }
}

class ReusableButton extends StatelessWidget {
  final String? text;
  final VoidCallback onPressed;
  final double width;
  final double height;
  final Color buttonColor;
  final bool isLoading;
  final Color textColor;
  final Text? textModify;

  const ReusableButton({
    Key? key,
    this.text,
    required this.onPressed,
    this.width = double.infinity,
    this.height = 50.0,
    this.buttonColor = primaryBlue,
    this.isLoading = false,
    this.textColor = kWhiteColor,
    this.textModify, // No default value
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ButtonStyle(
          backgroundColor: MaterialStateProperty.all<Color>(buttonColor),
        ),
        child: isLoading
            ? const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              )
            : textModify ??
                Text(
                  text!,
                  style: TextStyle(fontFamily: pBold, fontSize: 20.sp, color: textColor),
                  maxLines: 1,
                  softWrap: true,
                  overflow: TextOverflow.ellipsis,
                ),
      ),
    );
  }
}

class CustomButton extends StatelessWidget {
  final String text;
  final double width;
  final double height;
  final Color backgroundColor;
  final Color textColor;
  final VoidCallback onTap;

  const CustomButton({
    super.key,
    required this.text,
    required this.width,
    required this.height,
    required this.backgroundColor,
    required this.textColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(10.0),
          border: Border.all(color: Colors.black26, width: 1),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(color: textColor, fontSize: 16.0, fontWeight: FontWeight.w400),
          ),
        ),
      ),
    );
  }
}

class PresentationSliderDot extends StatefulWidget {
  final List<String> imageUrls;
  final List<ProductModel> sliderImageProductLinks;
  const PresentationSliderDot({Key? key, required this.imageUrls, required this.sliderImageProductLinks}) : super(key: key);

  @override
  State<PresentationSliderDot> createState() => _PresentationSliderDotState();
}

class _PresentationSliderDotState extends State<PresentationSliderDot> {
  int currentIndex = 0;
  final SwiperController _swiperController = SwiperController();

  @override
  void dispose() {
    _swiperController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 134.h,
          width: 342.w,
          child: Swiper(
            autoplay: true,
            autoplayDelay: 4000,
            controller: _swiperController,
            itemBuilder: (context, index) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(10.0),
                child: GestureDetector(
                  onTap: () {
                    final product = widget.sliderImageProductLinks[index];
                    if (product.link!.isNotEmpty) {

                      /*Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DWebViewPage(url: product.link ?? '', appBarName: '商业合作'),
                        ),
                      );*/
                      final url = product.link?.toString() ?? '';
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => DWebViewPageShopify(url: url)
                          ));
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10.0),
                      color: Colors.transparent,
                    ),
                    child: AspectRatio(
                      aspectRatio: 2.139,
                      child: CachedNetworkImage(
                        imageUrl: widget.imageUrls[index],
                        placeholder: (context, url) => const SizedBox(
                          width: 24,
                          height: 24,
                          child: Align(
                            alignment: Alignment.center,
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) => const Icon(Icons.error),
                      ),
                    ),
                  ),
                ),
              );
            },
            itemCount: widget.imageUrls.length,
            onIndexChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },
          ),
        ),
        SizedBox(height: 10.h),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.imageUrls.length,
            (index) => buildDot(index),
          ),
        ),
      ],
    );
  }

  Widget buildDot(int index) {
    return Container(
      width: 8,
      height: 8,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: currentIndex == index ? Theme.of(context).primaryColor : Colors.grey.shade300,
      ),
    );
  }
}
