import 'package:com.grozziie.printer/features/chat_final/provider/chat_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/local_background_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../common_function/function/clipboard_service/clipboard_service.dart';
import '../../common_function/function/redo_undo/undo_redo_manager.dart';
import '../../features/label_print/created_label/provider/multiple_widget_provider.dart';
import '../../features/label_print/created_label/provider/widgets_provider/background_images_provider.dart';
import '../../features/label_print/created_label/provider/widgets_provider/data_save_provider.dart';
import '../../features/label_print/created_label/provider/widgets_provider/line_provider.dart';
import '../../features/label_print/created_label/provider/widgets_provider/serial_number_provider.dart';
import '../../features/label_print/paper_size/provider/label_paper_size_provider.dart';
import '../../language_provider/language_provider.dart';
import '../../features/profile/provider/profile_provider.dart';
import '../../features/document_print/provider/dot_image_provider.dart';
import '../../features/bottom_nav_bar/provider/bottom_nav_provider.dart';
import '../../features/document_print/provider/dot_document_provider.dart';
import '../../data_layer/server/repository/product/product_repository.dart';
import '../../features/document_print/provider/thermal_image_provider.dart';
import '../../features/label_print/created_label/provider/widgets_provider/time_provider.dart';
import '../../features/label_print/created_label/provider/widgets_provider/text_provider.dart';
import '../../features/label_print/created_label/provider/widgets_provider/shape_provider.dart';
import '../../features/label_print/created_label/provider/widgets_provider/qrcode_provider.dart';
import '../../features/document_print/provider/thermal_document_provider.dart';
import '../../features/label_print/created_label/provider/widgets_provider/barcode_provider.dart';
import '../../features/label_print/created_label/provider/dashboard_provider.dart';
import '../../features/label_print/created_label/provider/widgets_provider/image_take_provider.dart';
import '../../features/label_print/server_label_model/provider/server_label_model_provider.dart';
import '../../features/label_print/label_dashboard/provider/label_dashboard_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/scan_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/table_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/widgets_provider/emoji_provider.dart';
import 'package:com.grozziie.printer/features/label_print/created_label/provider/common_provider.dart';

extension Providers on BuildContext {
  /// Auth section
  LanguageProvider get languageProvider => Provider.of<LanguageProvider>(this, listen: false);
  BottomNavProvider get bottomProvider => Provider.of<BottomNavProvider>(this, listen: false);

  /// product
  ProductRepository get productRepository => Provider.of<ProductRepository>(this, listen: false);

  /// created label
  LabelDashboardProvider get labelDashboardModelProvider => Provider.of<LabelDashboardProvider>(this, listen: false);
  ServerLabelModelProvider get serverLabelModelProvider => Provider.of<ServerLabelModelProvider>(this, listen: false);

  /// Paper Size
  ThermalLabelPaperSizeProvider get thermalLabelPaperSizeProvider =>
      Provider.of<ThermalLabelPaperSizeProvider>(this, listen: false);

  /// Label print
  DashboardProvider get dashBoardProvider => Provider.of<DashboardProvider>(this, listen: false);
  CommonFunctionProvider get commonProvider => Provider.of<CommonFunctionProvider>(this, listen: false);
  TextEditingProvider get textEditingProvider => Provider.of<TextEditingProvider>(this, listen: false);
  BarcodeProvider get barcodeProvider => Provider.of<BarcodeProvider>(this, listen: false);
  QrCodeProvider get qrCodeProvider => Provider.of<QrCodeProvider>(this, listen: false);
  TableProvider get tableProvider => Provider.of<TableProvider>(this, listen: false);
  ImageTakeProvider get imageTakeProvider => Provider.of<ImageTakeProvider>(this, listen: false);
  ScanProvider get scanProvider => Provider.of<ScanProvider>(this, listen: false);
  TimeDatePickerProvider get timeProvider => Provider.of<TimeDatePickerProvider>(this, listen: false);
  EmojiProvider get emojiProvider => Provider.of<EmojiProvider>(this, listen: false);
  SerialNumberProvider get serialNumberProvider => Provider.of<SerialNumberProvider>(this, listen: false);
  ShapeProvider get shapeProvider => Provider.of<ShapeProvider>(this, listen: false);
  LineProvide get lineProvider => Provider.of<LineProvide>(this, listen: false);
  BackgroundImagesProvider get backImagesProvider => Provider.of<BackgroundImagesProvider>(this, listen: false);
  DataSaveProvider get dataSaveProvider => Provider.of<DataSaveProvider>(this, listen: false);
  LocalBackgroundProvider get localBackgroundProvider => Provider.of<LocalBackgroundProvider>(this, listen: false);
  GlobalClipboardManager get copyPasteProvider => Provider.of<GlobalClipboardManager>(this, listen: false);
  GlobalUndoRedoManager get undoRedoProvider => Provider.of<GlobalUndoRedoManager>(this, listen: false);
  MultipleWidgetProvider get multipleWidgetProvider => Provider.of<MultipleWidgetProvider>(this, listen: false);

  /// Document Section
  DotDocumentProvider get dotPdfProvider => Provider.of<DotDocumentProvider>(this, listen: false);
  DotImageProvider get dotImageProvider => Provider.of<DotImageProvider>(this, listen: false);
  ThermalDocumentProvider get thermalPdfProvider => Provider.of<ThermalDocumentProvider>(this, listen: false);
  ThermalImageProvider get customImageProvider => Provider.of<ThermalImageProvider>(this, listen: false);

  /// Profile Screen
  ProfileProvider get profileProvider => Provider.of<ProfileProvider>(this, listen: false);

  ///
  ChatProvider get chatProvider => Provider.of<ChatProvider>(this, listen: false);
}
