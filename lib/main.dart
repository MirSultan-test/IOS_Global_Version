import 'package:com.grozziie.printer/utility/global_context.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/bottom_nav_bar.dart';
import 'package:com.grozziie.printer/chat_final/provider/chat_provider.dart';
import 'package:com.grozziie.printer/profile/provider/user_provider.dart';
import 'package:com.grozziie.printer/route/app_route.dart';
import 'package:com.grozziie.printer/shop/provider/cart_provider.dart';
import 'package:com.grozziie.printer/shop/provider/product_provider.dart';
import 'package:com.grozziie.printer/theme/custom_theme.dart';
import 'package:provider/provider.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'document_section/dot/provider/dot_pdf_provider.dart';
import 'document_section/thermal/provider/thermal_pdf_provider.dart';
import 'language_provider/language_provider.dart';
import 'package:com.grozziie.printer/utility/get_receive_path/get_receive_path.dart';
import 'package:com.grozziie.printer/document_section/dot/provider/dot_image_provider.dart';
import 'package:com.grozziie.printer/document_section/thermal/provider/thermal_image_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final String language = prefs.getString('language_code') ?? 'en-US';
  List<String> parts = language.split('-');
  final languageCode = parts[0];

  // get file path for native
  GlobalFilePath().initPlatformState();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  runApp(MultiProvider(providers: [
    ChangeNotifierProvider(create: (_) => ProductProvider()),
    ChangeNotifierProvider(create: (_) => CartProvider()),
    ChangeNotifierProvider(create: (_) => UserProvider()),
    ChangeNotifierProvider(create: (_) => LanguageProvider()),
    ChangeNotifierProvider(create: (_) => ChatProvider()),
    ChangeNotifierProvider(create: (_) => DotPdfProvider()),
    ChangeNotifierProvider(create: (_) => DotImageProvider()),
    ChangeNotifierProvider(create: (_) => ThermalPdfProvider()),
    ChangeNotifierProvider(create: (_) => ThermalImageProvider()),
  ], child: MyApp(locale: languageCode)));
}

class MyApp extends StatelessWidget {
  final String locale;
  MyApp({Key? key, required this.locale}) : super(key: key);
  final AppRouter _appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(360, 640),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? child) {
        return Consumer<LanguageProvider>(
          builder: (context, provider, child) {
            return MaterialApp(
              title: 'Grozziie',
              debugShowCheckedModeBanner: false,
              theme: CustomTheme.lightTheme,
              navigatorKey: GlobalContext.navigatorKey,
              onGenerateRoute: _appRouter.onGenerateRoute,
              locale: provider.appLocale == null ? Locale(locale) : context.watch<LanguageProvider>().appLocale,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate
              ],
              supportedLocales: const [
                Locale('en'),
                Locale('zh'),
                Locale('fil'),
                Locale('id'),
                Locale('ms'),
                Locale('th'),
                Locale('vi')
              ],
            );
          },
        );
      },
      child: const BottomNavBar(),
    );
  }
}
