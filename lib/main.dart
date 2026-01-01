import 'package:com.grozziie.printer/common_function/style/slider/provider/slider_provider.dart';
import 'package:com.grozziie.printer/data_layer/server/repository/product/product_repository.dart';
import 'package:com.grozziie.printer/features/base_section/provider/base_provider.dart';
import 'package:com.grozziie.printer/features/bottom_nav_bar/provider/bottom_nav_provider.dart';
import 'package:com.grozziie.printer/features/chat_final/provider/chat_provider.dart';
import 'package:com.grozziie.printer/features/videos/provider/video_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/addemployeeprovider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/daily_attendance_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/employee_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/home_page_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/sub_admin_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/task_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/provider/time_provider.dart';
import 'package:com.grozziie.printer/features/face_attendance_features/services/face_embedder.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/common_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/barcode_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/emoji_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/image_take_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/line_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/qrcode_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/scan_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/shape_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/table_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/text_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/time_provider.dart';
import 'package:com.grozziie.printer/features/label_print/label_dashboard/provider/label_dashboard_provider.dart';
import 'package:com.grozziie.printer/features/label_print/paper_size/provider/label_paper_size_provider.dart';
import 'package:com.grozziie.printer/features/label_print/server_label_model/provider/server_label_model_provider.dart';
import 'package:com.grozziie.printer/features/profile/provider/profile_provider.dart';
import 'package:com.grozziie.printer/route/app_route.dart';
import 'package:com.grozziie.printer/route/route_name.dart';
import 'package:com.grozziie.printer/shop/provider/cart_provider.dart';
import 'package:com.grozziie.printer/shop/provider/product_provider.dart';
import 'package:com.grozziie.printer/utility/global_context.dart';
import 'package:com.grozziie.printer/utility/internet_manager/network_manager.dart';
import 'package:com.grozziie.printer/utility/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'common_function/function/clipboard_service/clipboard_service.dart';
import 'common_function/function/font_load.dart';
import 'common_function/function/redo_undo/undo_redo_manager.dart';
import 'features/auto_chatboot/auto_chat_provider.dart';
import 'features/document_print/provider/dot_document_provider.dart';
import 'features/document_print/provider/dot_image_provider.dart';
import 'features/document_print/provider/thermal_image_provider.dart';
import 'features/label_print/created_label/provider/multiple_widget_provider.dart';
import 'features/face_attendance_features/localData/face_localdata.dart';
import 'features/face_attendance_features/provider/admin_management_provider.dart';
import 'features/face_attendance_features/provider/admin_navigation_provider.dart';
import 'features/face_attendance_features/provider/deptDesigProvider.dart';
import 'features/face_attendance_features/provider/device_management_provider.dart';
import 'features/face_attendance_features/provider/employee_attendance_provider.dart';
import 'features/face_attendance_features/provider/employee_navigation_provider.dart';
import 'features/face_attendance_features/provider/employee_payperiod_and_rule_provider.dart';
import 'features/face_attendance_features/provider/employee_side_leave_provider.dart';
import 'features/face_attendance_features/provider/leave_application_provider.dart';
import 'features/label_print/created_label/provider/dashboard_provider.dart';
import 'features/label_print/created_label/provider/widgets_provider/background_images_provider.dart';
import 'features/label_print/created_label/provider/widgets_provider/data_save_provider.dart';
import 'features/label_print/created_label/provider/widgets_provider/local_background_provider.dart';
import 'features/label_print/created_label/provider/widgets_provider/serial_number_provider.dart';
import 'features/label_print/paper_size/provider/dot_label_paper_size_provider.dart';
import 'features/online_printer/provider/shop_provider.dart';
import 'features/profile/provider/user_provider.dart';
import 'language_provider/language_provider.dart';
import 'utility/get_receive_path/get_receive_path.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // get share pdf file
  GlobalFilePath().initPlatformState();

  InternetManager.instance.initialize();
  await ScreenUtil.ensureScreenSize();
  await loadFontList();
  await FaceLocalData.initialize();
  await FaceEmbedder().initialize();

  final prefs = await SharedPreferences.getInstance();
  final String language = prefs.getString('language_code') ?? 'en-US';
  List<String> parts = language.split('-');
  final languageCode = parts[0];

  /// background call data
  printModels = await fetchModelInfo();
  dotPrintModels = await getDotHeightModel();

  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => LanguageProvider()),
      ChangeNotifierProvider(create: (_) => SliderProvider()),
      ChangeNotifierProvider(create: (_) => BottomNavProvider()),
      ChangeNotifierProvider(create: (_) => ProductRepository()),
      ChangeNotifierProvider(create: (_) => BaseProvider()),
      ChangeNotifierProvider(create: (_) => LabelDashboardProvider()),
      ChangeNotifierProvider(create: (_) => ServerLabelModelProvider()),
      ChangeNotifierProvider(create: (_) => ThermalLabelPaperSizeProvider()),
      ChangeNotifierProvider(create: (_) => ProfileProvider()),
      ChangeNotifierProvider(create: (_) => DotDocumentProvider()),
      ChangeNotifierProvider(create: (_) => DotImageProvider()),
      ChangeNotifierProvider(create: (_) => ThermalImageProvider()),

      // label print
      ChangeNotifierProvider(create: (_) => DashboardProvider()),
      ChangeNotifierProvider(create: (_) => CommonFunctionProvider()),
      ChangeNotifierProvider(create: (_) => TextEditingProvider()),
      ChangeNotifierProvider(create: (_) => BarcodeProvider()),
      ChangeNotifierProvider(create: (_) => QrCodeProvider()),
      ChangeNotifierProvider(create: (_) => TableProvider()),
      ChangeNotifierProvider(create: (_) => ImageTakeProvider()),
      ChangeNotifierProvider(create: (_) => ScanProvider()),
      ChangeNotifierProvider(create: (_) => TimeDatePickerProvider()),
      ChangeNotifierProvider(create: (_) => EmojiProvider()),
      ChangeNotifierProvider(create: (_) => SerialNumberProvider()),
      ChangeNotifierProvider(create: (_) => ShapeProvider()),
      ChangeNotifierProvider(create: (_) => LineProvide()),
      ChangeNotifierProvider(create: (_) => BackgroundImagesProvider()),
      ChangeNotifierProvider(create: (_) => DataSaveProvider()),
      ChangeNotifierProvider(create: (_) => VideoProvider()),
      ChangeNotifierProvider(create: (_) => LocalBackgroundProvider()),
      ChangeNotifierProvider(create: (_) => DotLabelPaperSizeProvider()),
      ChangeNotifierProvider(create: (_) => DotLabelPaperSizeProvider()),
      ChangeNotifierProvider(create: (_) => DotLabelPaperSizeProvider()),
      ChangeNotifierProvider(create: (_) => GlobalUndoRedoManager()),
      ChangeNotifierProvider(create: (_) => GlobalClipboardManager()),
      ChangeNotifierProvider(create: (_) => MultipleWidgetProvider()),

      //old
      ChangeNotifierProvider(create: (_) => ProductProvider()),
      ChangeNotifierProvider(create: (_) => CartProvider()),
      ChangeNotifierProvider(create: (_) => UserProvider()),
      ChangeNotifierProvider(create: (_) => ChatProvider()),
      ChangeNotifierProvider(create: (_) => AutoChatProvider()),
      ChangeNotifierProvider(create: (_) => ShopProvider()),

      //face attendance
      ChangeNotifierProvider(create: (_) => AddEmployeeProvider()),
      ChangeNotifierProvider(create: (_) => DailyAttendanceProvider()),
      ChangeNotifierProvider(create: (_) => EmployeeProvider()),
      ChangeNotifierProvider(create: (_) => HomePageProvider()),
      ChangeNotifierProvider(create: (_) => TaskProvider()),
      ChangeNotifierProvider(create: (_) => AdminNavigationProvider()),
      ChangeNotifierProvider(create: (_) => EmployeeNavigationProvider()),
      ChangeNotifierProvider(create: (_) => DeviceManagementProvider()),
      // ChangeNotifierProvider(create: (_) => EmployeeMessageProvider()),
      ChangeNotifierProvider(create: (_) => EmployeeAttendanceProvider()),
      ChangeNotifierProvider(create: (_) => LeaveApplicationProvider()),
      ChangeNotifierProvider(create: (_) => EmployeeSideLeaveProvider()),
      ChangeNotifierProvider(create: (_) => AdminManagementProvider()),
      ChangeNotifierProvider(create: (_) => TimeProvider()),
      ChangeNotifierProvider(create: (_) => EmployeePayperiodAndRuleProvider()),
      ChangeNotifierProvider(create: (_) => SubAdminProvider()),
      ChangeNotifierProvider(create: (_) => DeptDesigProvider()),
    ],
    child: MyApp(locale: languageCode),
  ));
}

class MyApp extends StatelessWidget {
  final String locale;
  const MyApp({super.key, required this.locale});

  @override
  Widget build(BuildContext context) {
    ScreenUtil.init(context);
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? child) {
        return Consumer<LanguageProvider>(
          builder: (context, provider, child) {
            return GlobalMediaQueryWrapper(
              fixedScale: 0.95,
              child: MaterialApp(
                title: 'Grozziie',
                debugShowCheckedModeBanner: false,
                theme: DAppTheme.lightTheme,
                navigatorKey: GlobalContext.navigatorKey,
                onGenerateRoute: AppRouter.generateRoute,
                initialRoute: RouteNames.splashScreen,
                locale: provider.appLocale ?? Locale(locale),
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
                  Locale('vi'),
                  Locale('ja'),
                  Locale('pt'),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
