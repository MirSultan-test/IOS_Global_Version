import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/bottom_nav_bar.dart';
import 'package:com.grozziie.printer/chat_final/chat_screen.dart';
import 'package:com.grozziie.printer/checkout/add_billing_address.dart';
import 'package:com.grozziie.printer/checkout/checkout_screen.dart';
import 'package:com.grozziie.printer/checkout/checkout_screen_from_details.dart';
import 'package:com.grozziie.printer/checkout/payment_screen.dart';
import 'package:com.grozziie.printer/profile/about_us.dart';
import 'package:com.grozziie.printer/profile/business_cooperation.dart';
import 'package:com.grozziie.printer/profile/edit_profile.dart';
import 'package:com.grozziie.printer/profile/faq.dart';
import 'package:com.grozziie.printer/profile/feedback.dart';
import 'package:com.grozziie.printer/profile/help_center.dart';
import 'package:com.grozziie.printer/profile/model/address_model.dart';
import 'package:com.grozziie.printer/profile/user_address.dart';
import 'package:com.grozziie.printer/ui/base_screen.dart';
import 'package:com.grozziie.printer/created_label_widgets/main/thermal_printer/dashboard_screen.dart';
import 'package:com.grozziie.printer/ui/dot_model_screen.dart';
import 'package:com.grozziie.printer/created_label_widgets/main/thermal_printer/model_page.dart';
import 'package:com.grozziie.printer/ui/print_page_size.dart';
import 'package:com.grozziie.printer/ui/software_download.dart';
import 'package:com.grozziie.printer/ui/thermal_model_screen.dart';
import 'package:com.grozziie.printer/videos/video_screen.dart';
import '../checkout/card_screen.dart';
import '../created_label_widgets/main/thermal_printer/created_level_main.dart';
import '../ui/attendence_model_screen.dart';
import '../ui/signup_screen.dart';
import '../profile/clear_cache.dart';
import '../profile/my_documents.dart';
import '../profile/profile_screen.dart';
import '../shop/cart_screen.dart';
import '../shop/model/color_image_model.dart';
import '../shop/model/product_model.dart';
import '../shop/product_details.dart';
import '../ui/manual_screen.dart';
import '../ui/signin_screen.dart';
import '../ui/splash_screen.dart';
import '../ui/user_guide_screen.dart';

class AppRouter {
  Route? onGenerateRoute(RouteSettings routeSettings) {
    switch (routeSettings.name) {
      case '/':
        return MaterialPageRoute(builder: (_) => const Splashscreen());

      case '/signInScreen':
        return MaterialPageRoute(builder: (_) => const SignInScreen());

      case '/signUpScreen':
        return MaterialPageRoute(builder: (_) => const SignUpScreen());

      case '/bottom_nav_bar':
        return MaterialPageRoute(builder: (_) => const BottomNavBar());

      case '/baseScreen':
        return MaterialPageRoute(builder: (_) => const BaseScreen());

      case '/profileScreen':
        return MaterialPageRoute(builder: (_) => const ProfileScreen());

      case '/videoScreen':
        return MaterialPageRoute(builder: (_) => const VideoScreen());

      case '/dashboardScreen':
        return MaterialPageRoute(builder: (_) => const DashboardScreen());

      case '/createLabel':
        return MaterialPageRoute(builder: (_) => const CreatedContainerMain());

      case '/printPageDesign':
        return MaterialPageRoute(builder: (_) => const PrintPageDesign());

      case '/modelScreen':
        return MaterialPageRoute(builder: (_) => const ModelScreen());

      case '/manualScreen':
        return MaterialPageRoute(builder: (_) => const ManualScreen());

      case '/dotScreen':
        return MaterialPageRoute(builder: (_) => const DotModel());

      case '/thermalScreen':
        return MaterialPageRoute(builder: (_) => const ThermalModel());

      case '/attendanceScreen':
        return MaterialPageRoute(builder: (_) => const AttendanceModel());

      case '/userGuideScreen':
        ProductModel product = routeSettings.arguments as ProductModel;
        return MaterialPageRoute(builder: (_) => UserGuideScreen(product: product));

      case '/softwareScreen':
        return MaterialPageRoute(builder: (_) => const SoftwareDownloadPage());

      /* Profile */

      case '/documentScreen':
        return MaterialPageRoute(builder: (_) => const MyDocument());

      case '/cacheScreen':
        return MaterialPageRoute(builder: (_) => const ClearCache());

      case '/addressPage':
        return MaterialPageRoute(builder: (_) => UserAddress());

      case '/helpScreen':
        return MaterialPageRoute(builder: (_) => const HelpScreen());

      case '/businessScreen':
        return MaterialPageRoute(builder: (_) => const BusinessCooperation());

      case '/faqScreen':
        return MaterialPageRoute(builder: (_) => FAQ());

      case '/aboutUsScreen':
        return MaterialPageRoute(builder: (_) => const AboutUs());

      case '/feedbackScreen':
        return MaterialPageRoute(builder: (_) => const FeedbackScreen());

      case '/editProfileScreen':
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());

      /// Shop section

      case '/productDetailsScreen':
        ProductModel product = routeSettings.arguments as ProductModel;
        return MaterialPageRoute(builder: (_) => ProductDetails(product: product));

      case '/cartScreen':
        return MaterialPageRoute(builder: (_) => const CartScreen());

      /// Checkout section

      case '/checkoutScreen':
        return MaterialPageRoute(builder: (_) => const CheckoutScreen());

      case '/checkoutScreenFromDetails':
        Map<String, dynamic> arguments = routeSettings.arguments as Map<String, dynamic>;

        ColorImageModel product = arguments['product'] as ColorImageModel;
        int qty = arguments['qty'] as int;

        return MaterialPageRoute(
          builder: (_) => CheckoutScreenFromDetails(product: product, qty: qty),
        );

      case '/addBillingAddress':
        AddressModel address = routeSettings.arguments as AddressModel;
        return MaterialPageRoute(builder: (_) => AddBillingAddressScreen(addressModel: address));

      case '/addNewBillingAddress':
        return MaterialPageRoute(builder: (_) => const AddBillingAddressScreen());

      case '/cardScreen':
        return MaterialPageRoute(builder: (_) => const CardScreen());

      case '/paymentScreen':
        return MaterialPageRoute(builder: (_) => const PaymentScreen());

      /// chat Section

      case '/chatScreen':
        return MaterialPageRoute(builder: (_) => const ChatScreen());

      default:
        return null;
    }
  }
}
