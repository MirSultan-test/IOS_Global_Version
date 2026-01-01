
import 'package:com.grozziie.printer/features/authentication/security/views/forget_password.dart';
import 'package:com.grozziie.printer/features/authentication/security/views/security_and_password.dart';
import 'package:com.grozziie.printer/features/authentication/security/views/set_new_password.dart';
import 'package:com.grozziie.printer/features/base_section/view/base_screen.dart';
import 'package:com.grozziie.printer/features/bottom_nav_bar/view/bottom_nav_screen.dart';
import 'package:com.grozziie.printer/features/chat_final/chat_screen.dart';
import 'package:com.grozziie.printer/features/label_print/label_dashboard/view/dot_label_dashboard.dart';
import 'package:com.grozziie.printer/features/label_print/label_dashboard/view/thermal_label_dashboard.dart';
import 'package:com.grozziie.printer/features/label_print/paper_size/view/dot_label_paper_size.dart';
import 'package:com.grozziie.printer/features/label_print/paper_size/view/thermal_label_paper_size.dart';
import 'package:com.grozziie.printer/features/profile/view/widgets/about_us.dart';
import 'package:com.grozziie.printer/route/route_name.dart';
import 'package:flutter/material.dart';
import '../data_layer/server/model/product/product_model.dart';
import '../features/authentication/signing/view/signing_screen.dart';
import '../features/authentication/signup/view/signup_screen.dart';
import '../features/authentication/splash/view/splash_screen.dart';
import '../features/document_print/view/dot_document_screen.dart';
import '../features/document_print/view/dot_image_screen.dart';
import '../features/document_print/view/thermal_document_screen.dart';
import '../features/document_print/view/thermal_image_screen.dart';
import '../features/label_print/server_label_model/view/dot_label_model.dart';
import '../features/label_print/server_label_model/view/thermal_label_model.dart';
import '../features/online_printer/online_printer_main.dart';
import '../features/profile/view/widgets/user_address.dart';
import '../features/videos/view/video_screen.dart';
import '../shop/product_details.dart';

class AppRouter {
  AppRouter._();

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      /// Auth screen
      case RouteNames.splashScreen:
        return MaterialPageRoute(builder: (_) => const Splashscreen());

      case RouteNames.signInScreen:
        return MaterialPageRoute(builder: (_) => const SignInScreen());

      case RouteNames.signUpScreen:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());

      case RouteNames.securityAndPasswordScreen:
        return MaterialPageRoute(builder: (_) => const SecurityAndPassword());


      // case RouteNames.verification1:
      //   return MaterialPageRoute(builder: (_) =>  Verification1());

        case RouteNames.forgetPassword:
        return MaterialPageRoute(builder: (_) =>  ForgetPassword());

      case RouteNames.setNewPassword:
        return MaterialPageRoute(builder: (_) =>  SetNewPassword());

      /// Dashboard screen
      case RouteNames.mainScreen:
        return MaterialPageRoute(builder: (_) => const BottomNavBarScreen());

      case RouteNames.baseScreen:
        return MaterialPageRoute(builder: (_) => const BaseScreen());

      /// Document screen
      case RouteNames.thermalDocumentScreen:
        return MaterialPageRoute(builder: (_) {
          final args = settings.arguments as List<String>? ?? [];
          return ThermalDocumentScreen(documentPaths: args);
        });

      case RouteNames.thermalImageScreen:
        return MaterialPageRoute(builder: (_) {
          final args = settings.arguments as List<String>? ?? [];
          return ThermalImageScreen(imagePaths: args);
        });

      case RouteNames.dotDocumentScreen:
        return MaterialPageRoute(builder: (_) {
          final args = settings.arguments as List<String>? ?? [];
          return DotDocumentScreen(documentPaths: args);
        });

      case RouteNames.dotImageScreen:
        return MaterialPageRoute(builder: (_) {
          final args = settings.arguments as List<String>? ?? [];
          return DotImageScreen(imagePaths: args);
        });

      /// Crated label thermal screen
      case RouteNames.thermalLabelDashboardScreen:
        return MaterialPageRoute(
            builder: (_) => const ThermalLabelDashboardScreen());

      case RouteNames.thermalLabelModelScreen:
        return MaterialPageRoute(
            builder: (_) => const ThermalLabelModelScreen());

      case RouteNames.thermalLabelPaperSizeScreen:
        return MaterialPageRoute(builder: (_) => const ThermalLabelPaperSize());

      /// Crated label Dot screen
      case RouteNames.dotLabelDashboardScreen:
        return MaterialPageRoute(
            builder: (_) => const DotLabelDashboardScreen());

      case RouteNames.dotLabelModelScreen:
        return MaterialPageRoute(builder: (_) => const DotLabelModelScreen());

      case RouteNames.dotLabelPaperSizeScreen:
        return MaterialPageRoute(builder: (_) => const DotLabelPaperSize());

      case RouteNames.videoScreen:
        return MaterialPageRoute(builder: (_) => const VideoScreen());

      case RouteNames.chatScreen:
        return MaterialPageRoute(builder: (_) => const ChatScreen());

      case RouteNames.productsDetailsScreen:
        ProductModel product = settings.arguments as ProductModel;
        return MaterialPageRoute(
            builder: (_) => ProductDetails(product: product));

      /// Profile screen
      case RouteNames.addressScreen:
        return MaterialPageRoute(builder: (_) => const UserAddress());

      case RouteNames.aboutUsScreen:
        return MaterialPageRoute(builder: (_) => const AboutUs());

      /// online printer
      case RouteNames.onlinePrinterMain:
        return MaterialPageRoute(builder: (_) => OnlinePrinterMain());

      default:
        return MaterialPageRoute(builder: (_) => const Splashscreen());
    }
  }
}
