import 'dart:convert';
import 'dart:io';
import 'package:com.grozziie.printer/utility/extension/text_extensions.dart';
import 'package:excel/excel.dart' as ex;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:url_launcher/url_launcher.dart';
import '../../../attendance_machine/utils/blu_constant.dart';
import '../../../common_function/function/bluetooth_handler.dart';
import '../../../common_function/function/connect_device_All2.dart';
import '../../../common_function/function/connect_device_all.dart';
import '../../../common_function/style/button/cancel_button.dart';
import '../../../common_function/style/button/card_option_button.dart';
import '../../../common_function/style/button/primary_button.dart';
import '../../../common_function/style/modal_bottom_sheet/primary_bottom_sheet.dart';
import '../../../network/network.dart';
import '../../../route/route_name.dart';
import '../../../utility/constants/colors.dart';
import '../../../utility/default_sizes/sizes.dart';
import '../../../utility/global_context.dart';
import '../../../utility/local_storage/local_data.dart';
import '../../../utility/snackbar_toast/snack_bar.dart';
import '../../base_section/provider/base_provider.dart';
import '../../base_section/view/widgets/widget.dart';
import '../../base_section/view/widgets/wifi.dart';

int dateTimeToTimestamp(DateTime date) {
  return date.millisecondsSinceEpoch ~/ 1000;
}

String timestampToDate(int timestamp) {
  final dt = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
  return "${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}";
}

Future<void> connectPrinter({
  required BuildContext context,
  required String deviceKey,
  required String deviceNameKey,
  required String printerTitle,
  required String type,
  required String dashboardRoute,
  required void Function()? onConnected,
}) async {
  BluetoothHandler.checkBluetoothPermission(
    onBluetoothOn: () async {
      final baseProvider = Provider.of<BaseProvider>(context, listen: false);
      var hasDevice = await LocalData.getLocalData<String>(deviceKey) != null;
      final bluetoothName = await LocalData.getLocalData<String>(deviceNameKey);
      await BluetoothConstants.connectedDevice?.disconnect();
      final name = await LocalData.getLocalData<String>("isCheckWifiBluetoothSectionForThermal");
      if (hasDevice) {
        PrimaryBottomSheet.showBottomSheet(
          context: context,
          widget: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(bluetoothName.toString()),
                  Text(name == "Bluetooth" ? AppLocalizations.of(context)!.bluetooth : AppLocalizations.of(context)!.wiFi),
                ],
              ),
              SizedBox(height: DSizes.spaceBtwItems.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Row(
                      children: [
                        const Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
                        Text(
                          printerTitle,
                          style: const TextStyle(fontSize: 14),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                  buildAddAnotherDeviceButtonForOnline(
                    context: context,
                    printerTitle: printerTitle,
                    deviceKey: deviceKey,
                    type: type,
                    dashboardRoute: dashboardRoute,
                    baseProvider: baseProvider,
                    onConnected: onConnected,
                  ),
                ],
              ),
            ],
          ),
        );
      } else {
        PrimaryBottomSheet.showBottomSheet(
          context: context,
          bottomTitle: Text(printerTitle),
          widget: buildScanManualOptionsForOnline(
            context: context,
            deviceKey: deviceKey,
            printerTitle: printerTitle,
            type: type,
            dashboardRoute: dashboardRoute,
            baseProvider: baseProvider,
            onConnected: onConnected,
          ),
        );
      }
    },
  );
}

Widget buildAddAnotherDeviceButtonForOnline({
  required BuildContext context,
  required String printerTitle,
  required String deviceKey,
  required String type,
  required String dashboardRoute,
  required BaseProvider baseProvider,
  VoidCallback? onConnected,
}) {
  return SizedBox(
    width: 180.w,
    child: TextButton.icon(
      style: TextButton.styleFrom(
        backgroundColor: Colors.blue.withOpacity(0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      onPressed: () async {
        Navigator.of(context).pop();
        PrimaryBottomSheet.showBottomSheet(
          context: context,
          isDismissible: false,
          bottomTitle: Text(
            printerTitle,
            style: TextStyle(fontSize: 14),
          ),
          widget: buildScanManualOptionsForOnline(
            context: context,
            deviceKey: deviceKey,
            printerTitle: printerTitle,
            type: type,
            dashboardRoute: dashboardRoute,
            baseProvider: baseProvider,
            onConnected: onConnected,
          ),
        );
      },
      icon: Icon(Icons.print, color: DColors.primary),
      label: Text(
        AppLocalizations.of(context)!.addAnotherDevice,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(color: DColors.primary, fontSize: 14),
      ),
    ),
  );
}

Widget buildScanManualOptionsForOnline({
  required BuildContext context,
  required String deviceKey,
  required String printerTitle,
  required String type,
  required String dashboardRoute,
  required BaseProvider baseProvider,
  VoidCallback? onConnected,
}) {
  return Row(
    children: [
      /// 🔹 SCAN BUTTON
      CardOptionButton(
        imagePath: 'assets/home/scan.png',
        title: AppLocalizations.of(context)!.scan,
        onTap: () async {
          Navigator.pop(context);
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => ConnectDevice2All(
                      deviceName: deviceKey,
                      onConnected: onConnected, // Add this!
                    )),
          );

          if (result == true) {
            final bluetoothName = await LocalData.getLocalData<String>('thermalDeviceName');

            bool isZap = await isZipModelForThermal(bluetoothName!);
            print(isZap);
            PrimaryBottomSheet.showBottomSheet(
              context: context,
              bottomTitle: Text(
                AppLocalizations.of(context)!.connectDevice,
                style: TextStyle(fontSize: 14),
              ),
              widget: buildBottomSheetOptionsForBTorWIFIForThermalOnline(
                  context: context, type: type, dashboardRoute: dashboardRoute, baseProvider: baseProvider, zapModel: isZap),
            );
          }
        },
      ),

      SizedBox(width: DSizes.spaceBtwItems.w),

      /// 🔹 MANUAL CONNECT BUTTON
      CardOptionButton(
        height: 100.h,
        imagePath: 'assets/home/input.png',
        title: AppLocalizations.of(context)!.connectManually,
        onTap: () async {
          Navigator.pop(context);
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => ConnectDeviceAll(
                      deviceName: deviceKey,
                      onConnected: onConnected,
                    )),
          );

          if (result == true) {
            final bluetoothName = await LocalData.getLocalData<String>('thermalDeviceName');

            bool isZap = await isZipModelForThermal(bluetoothName!);
            print(isZap);
            PrimaryBottomSheet.showBottomSheet(
              context: context,
              bottomTitle: Text(
                AppLocalizations.of(context)!.connectDevice,
                style: TextStyle(fontSize: 14),
              ),
              widget: buildBottomSheetOptionsForBTorWIFIForThermalOnline(
                  context: context, type: type, dashboardRoute: dashboardRoute, baseProvider: baseProvider, zapModel: isZap),
            );
          }
        },
      ),
    ],
  );
}

Widget _connectedBottomWidget({
  required BuildContext context,
  required String bluetoothName,
  required BaseProvider baseProvider,
  VoidCallback? onConnected,
}) {
  return Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(bluetoothName),
          Text(AppLocalizations.of(context)!.bluetooth),
        ],
      ),
      SizedBox(height: DSizes.spaceBtwItems.h),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.pushNamed(context, RouteNames.mainScreen);
            },
            child: Row(
              children: [
                Icon(Icons.arrow_back_ios, color: Colors.black, size: 20),
                Text(
                  AppLocalizations.of(context)!.thermalPrinter,
                  style: TextStyle(fontSize: 14),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                ),
              ],
            ),
          ),
          buildAddAnotherDeviceButtonForOnline(
            context: context,
            printerTitle: AppLocalizations.of(context)!.thermalPrinter,
            deviceKey: 'thermalDevice',
            type: 'THERMAL',
            dashboardRoute: RouteNames.thermalLabelDashboardScreen,
            baseProvider: baseProvider,
            onConnected: onConnected,
          ),
        ],
      ),
    ],
  );
}

Future<void> exportOrdersToExcel(
  List<dynamic> orders,
  List<int> selectedIndexes,
  String platform,
) async {
  try {
    var excel = ex.Excel.createExcel();
    var sheet = excel[excel.sheets.keys.first];

    if (platform == "TikTok") {
      final headers = [
        "Order ID",
        "Order Status",
        "Created Time",
        "Updated Time",
        "Buyer Email",
        "Payment Method",
        "COD",
        "Recipient Name",
        "Recipient Phone",
        "Full Address",
        "Country",
        "State",
        "District",
        "Post Code",
        "Item ID",
        "Product Name",
        "SKU Name",
        "Seller SKU",
        "Original Price",
        "Sale Price",
        "Platform Discount",
        "Seller Discount",
        "Shipping Provider",
        "Tracking Number",
      ];

      sheet.appendRow(headers);

      for (int index in selectedIndexes) {
        final order = orders[index];
        final address = order['recipientAddress'] ?? {};
        final districts = address['districtInfo'] as List? ?? [];

        String country = '';
        String state = '';
        String district = '';

        for (var d in districts) {
          final level = d['addressLevel'];
          final name = d['addressName'] ?? '';
          if (level == 'L0') country = name;
          if (level == 'L1') state = name;
          if (level == 'L2') district = name;
        }

        final lineItems = order['lineItems'] as List? ?? [];

        for (var item in lineItems) {
          sheet.appendRow([
            order['id']?.toString() ?? '',
            order['status']?.toString() ?? '',
            _formatTimestamp(order['createTime']),
            _formatTimestamp(order['updateTime']),
            order['buyerEmail']?.toString() ?? '',
            order['paymentMethodName']?.toString() ?? '',
            order['isCod'] == true ? 'YES' : 'NO',
            address['name']?.toString() ?? '',
            address['phoneNumber']?.toString() ?? '',
            address['fullAddress']?.toString() ?? '',
            country,
            state,
            district,
            address['postalCode']?.toString() ?? '',
            item['id']?.toString() ?? '',
            item['productName']?.toString() ?? '',
            item['skuName']?.toString() ?? '',
            item['sellerSku']?.toString() ?? '',
            item['originalPrice']?.toString() ?? '',
            item['salePrice']?.toString() ?? '',
            item['platformDiscount']?.toString() ?? '',
            item['sellerDiscount']?.toString() ?? '',
            item['shippingProviderName']?.toString() ?? '',
            item['trackingNumber']?.toString() ?? '',
          ]);
        }
      }
    } else if (platform == "Lazada") {
      final headers = [
        "Order ID",
        "Order Status",
        "Created At",
        "Updated At",
        "Buyer First Name",
        "Buyer Last Name",
        "Buyer Phone",
        "Shipping Address",
        "Shipping City",
        "Shipping Country",
        "Shipping Post Code",
        "Item ID",
        "Item Name",
        "Variation",
        "SKU",
        "Quantity",
        "Original Price",
        "Paid Price",
        "Voucher Amount",
        "Shipping Provider",
        "Tracking Code",
      ];

      sheet.appendRow(headers);

      for (int index in selectedIndexes) {
        final order = orders[index];
        final shipping = order['address_shipping'] ?? {};
        final items = order['orderItemInfo'] as List? ?? [];

        final addressParts = [
          shipping['address1'],
          shipping['address2'],
          shipping['address3'],
          shipping['address4'],
          shipping['address5'],
        ].where((a) => a != null && a.toString().isNotEmpty).join(', ');

        for (var item in items) {
          sheet.appendRow([
            order['order_id']?.toString() ?? '',
            item['status']?.toString() ?? '',
            order['created_at']?.toString() ?? '',
            order['updated_at']?.toString() ?? '',
            order['customer_first_name']?.toString() ?? '',
            order['customer_last_name']?.toString() ?? '',
            shipping['phone']?.toString() ?? '',
            addressParts,
            shipping['city']?.toString() ?? '',
            shipping['country']?.toString() ?? '',
            shipping['post_code']?.toString() ?? '',
            item['order_item_id']?.toString() ?? '',
            item['name']?.toString() ?? '',
            item['variation']?.toString() ?? '',
            item['sku']?.toString() ?? '',
            '1',
            item['item_price']?.toString() ?? '',
            item['paid_price']?.toString() ?? '',
            item['voucher_amount']?.toString() ?? '',
            item['shipment_provider']?.toString() ?? '',
            item['tracking_code']?.toString() ?? '',
          ]);
        }
      }
    } else if (platform == "Shopee") {
      final headers = [
        "Order SN",
        "Order Status",
        "Create Time",
        "Update Time",
        "Ship By Date",
        "Currency",
        "Total Amount",
        "Recipient Name",
        "Recipient Phone",
        "Full Address",
        "City",
        "State",
        "Zip Code",
        "Item ID",
        "Item Name",
        "Model ID",
        "Model Name",
        "Quantity",
        "Original Price",
        "Discounted Price",
        "Item Total",
        "Tracking Number",
      ];

      sheet.appendRow(headers);

      for (int index in selectedIndexes) {
        final order = orders[index];
        final address = order['recipient_address'] ?? {};
        final items = order['item_list'] as List? ?? [];

        for (var item in items) {
          final qty = item['model_quantity_purchased'] ?? 0;
          final discountedPrice = item['model_discounted_price'] ?? 0;
          final qtyNum = qty is num ? qty : (int.tryParse(qty.toString()) ?? 0);
          final priceNum = discountedPrice is num ? discountedPrice : (double.tryParse(discountedPrice.toString()) ?? 0);
          final itemTotal = qtyNum * priceNum;

          sheet.appendRow([
            order['order_sn']?.toString() ?? '',
            order['order_status']?.toString() ?? '',
            _formatTimestamp(order['create_time']),
            _formatTimestamp(order['update_time']),
            _formatTimestamp(order['ship_by_date']),
            order['currency']?.toString() ?? '',
            order['total_amount']?.toString() ?? '',
            address['name']?.toString() ?? '',
            address['phone']?.toString() ?? '',
            address['full_address']?.toString() ?? '',
            address['city']?.toString() ?? '',
            address['state']?.toString() ?? '',
            address['zipcode']?.toString() ?? '',
            item['item_id']?.toString() ?? '',
            item['item_name']?.toString() ?? '',
            item['model_id']?.toString() ?? '',
            item['model_name']?.toString() ?? '',
            qtyNum.toString(),
            item['model_original_price']?.toString() ?? '0',
            priceNum.toString(),
            itemTotal.toString(),
            order['tracking_number']?.toString() ?? '',
          ]);
        }
      }
    }

    // ------------------ SAVING & SHARING LOGIC ------------------
    // Updated for both iOS & Android (Share Sheet approach)

    // 1. Temporary directory get kora (Cross-platform safe)
    final directory = await getTemporaryDirectory();
    String timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    String fileName = 'orders_$timestamp.xlsx';
    String outputPath = '${directory.path}/$fileName';

    // 2. File create kore data write kora
    final fileData = excel.encode();
    if (fileData != null) {
      File(outputPath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileData);

      // 3. Share sheet open kora (iOS: Save to Files, Android: Share/Save)
      // XFile use kora hoy share_plus package er jonno
      final result = await Share.shareXFiles(
        [XFile(outputPath)],
        text: 'Exported Orders List',
      );

      if (result.status == ShareResultStatus.success) {
        DSnackBar.successSnackBar(
          title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.downloadSuccessful,
        );
      }
    }
  } catch (e) {
    debugPrint("Export Error: $e"); // Developer er jonno log
    if (GlobalContext.navigatorKey.currentContext != null) {
      DSnackBar.errorSnackBar(
        title: AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.transferFailedStep,
      );
    }
  }
}

String _formatTimestamp(dynamic timestamp) {
  if (timestamp == null) return '';
  try {
    final ts = timestamp is int ? timestamp : int.tryParse(timestamp.toString()) ?? 0;
    if (ts == 0) return '';
    return DateFormat('yyyy-MM-dd HH:mm:ss').format(
      DateTime.fromMillisecondsSinceEpoch(ts * 1000),
    );
  } catch (_) {
    return '';
  }
}

/*void detailsDialogTiktok(BuildContext context, dynamic order) {
  try {

    print(order.toString());
    final lineItem =
        (order['lineItems'] != null && order['lineItems'].isNotEmpty) ? order['lineItems'][0] : null;

    final orderSource = order['commercePlatform'] ?? '-';
    final buyerNickname = order['recipientAddress']?['name'] ?? '-';
    final buyerEmail = order['buyerEmail'] ?? '-';
    final orderId = order['id'] ?? '-';
    final status = order['status'] ?? '-';
    final packageId = lineItem?['packageId']?.toString() ?? '-';
    final trackingNumber = lineItem?['trackingNumber'] ?? '-';
    final shippingProvider = lineItem?['shippingProviderName'] ?? '-';
    final deliveryType = order['deliveryType'] ?? '-';
    final deliveryOption = order['deliveryOptionName'] ?? '-';
    final sku = lineItem?['skuName'] ?? '-';
    final skuPrice = lineItem?['salePrice']?.toString() ?? '-';
    final quantity = '1';
    final shippingFee = order['payment']?['shippingFee']?.toString() ?? '-';
    final totalAmount = order['payment']?['totalAmount']?.toString() ?? '-';
    final paymentMethod = order['paymentMethodName'] ?? '-';
    final paidTime = order['paidTime'] != null ? timestampToDate(order['paidTime']) : '-';
    final region = order['recipientAddress']?['districtInfo'] != null
        ? order['recipientAddress']['districtInfo'].map((d) => d['addressName']).toList().join(', ')
        : '-';
    final shippingAddress = order['recipientAddress']?['fullAddress'] ?? '-';
    final sellerSKU = lineItem?['sellerSku'] ?? '-';
    final productName = lineItem?['productName'] ?? '-';
    final imageUrl = lineItem?['skuImage'];

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Padding(
          padding: REdgeInsets.only(bottom: 60),
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 600.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: REdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                              child: Text(AppLocalizations.of(context)!.tiktokOrderDetails,
                                  style: context.titleSmall)),
                          SizedBox(height: 10.0.h),
                          Center(
                            child: Container(
                              width: double.infinity,
                              height: 100.h,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.all(Radius.circular(8.0)),
                                color: DColors.grey.withOpacity(0.2),
                              ),
                              child: Image.network(
                                imageUrl ?? '',
                                fit: BoxFit.scaleDown,
                                errorBuilder: (_, __, ___) => Image.asset('assets/icons/printerIcon.png'),
                              ),
                            ),
                          ),
                          SizedBox(height: 10.0.h),
                          buildInfoRow(AppLocalizations.of(context)!.orderSource, orderSource),
                          buildInfoRow(AppLocalizations.of(context)!.buyerNickname, buyerNickname),
                          buildInfoRow(AppLocalizations.of(context)!.buyerEmail, buyerEmail),
                          buildInfoRow(AppLocalizations.of(context)!.orderId, orderId),
                          buildInfoRow(AppLocalizations.of(context)!.status, status),
                          buildInfoRow(AppLocalizations.of(context)!.packageId, packageId),
                          buildInfoRow(AppLocalizations.of(context)!.trackingNumber, trackingNumber),
                          buildInfoRow(AppLocalizations.of(context)!.shippingProvider, shippingProvider),
                          buildInfoRow(AppLocalizations.of(context)!.deliveryType, deliveryType),
                          buildInfoRow(AppLocalizations.of(context)!.deliveryOption, deliveryOption),
                          buildInfoRow(AppLocalizations.of(context)!.sku, sku),
                          buildInfoRow(AppLocalizations.of(context)!.skuPrice, skuPrice),
                          buildInfoRow(AppLocalizations.of(context)!.quantity, quantity),
                          buildInfoRow(AppLocalizations.of(context)!.shippingFee, shippingFee),
                          buildInfoRow(AppLocalizations.of(context)!.totalAmount, totalAmount),
                          buildInfoRow(AppLocalizations.of(context)!.paymentMethod, paymentMethod),
                          buildInfoRow(AppLocalizations.of(context)!.paidTime, paidTime),
                          buildInfoRow(AppLocalizations.of(context)!.region, region),
                          buildInfoRow(AppLocalizations.of(context)!.shippingAddress, shippingAddress),
                          buildInfoRow(AppLocalizations.of(context)!.sellerSku, sellerSKU),
                          buildInfoRow(AppLocalizations.of(context)!.productName, productName),
                          SizedBox(height: DSizes.spaceBtwItems),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 12.h, left: 16.w, right: 16.w),
                    child: CancelButton(
                      height: DSizes.buttonHeight,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  } catch (e) {
    DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToPick);
  }
}*/

void detailsDialogTiktok(BuildContext context, dynamic order) {
  try {
    final List<dynamic> lineItems = order['lineItems'] ?? [];
    final itemCount = lineItems.length;

    final orderSource = order['commercePlatform'] ?? '-';
    final buyerNickname = order['recipientAddress']?['name'] ?? '-';
    final buyerEmail = order['buyerEmail'] ?? '-';
    final orderId = order['id'] ?? '-';
    final status = order['status'] ?? '-';
    final deliveryType = order['deliveryType'] ?? '-';
    final deliveryOption = order['deliveryOptionName'] ?? '-';
    final shippingFee = order['payment']?['shippingFee']?.toString() ?? '-';
    final totalAmount = order['payment']?['totalAmount']?.toString() ?? '-';
    final paymentMethod = order['paymentMethodName'] ?? '-';
    final paidTime = order['paidTime'] != null ? timestampToDate(order['paidTime']) : '-';
    final region = order['recipientAddress']?['districtInfo'] != null
        ? order['recipientAddress']['districtInfo'].map((d) => d['addressName']).toList().join(', ')
        : '-';
    final shippingAddress = order['recipientAddress']?['fullAddress'] ?? '-';
    final shippingProvider = order['shippingProvider'] ?? '-';
    final trackingNumber = order['trackingNumber'] ?? '-';

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return Padding(
          padding: REdgeInsets.only(bottom: 60),
          child: Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: 600.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: REdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Text(
                              AppLocalizations.of(context)!.tiktokOrderDetails,
                              style: context.titleSmall,
                            ),
                          ),
                          SizedBox(height: 10.0.h),

                          // Order Info
                          buildInfoRow(AppLocalizations.of(context)!.orderSource, orderSource),
                          buildInfoRow(AppLocalizations.of(context)!.buyerNickname, buyerNickname),
                          buildInfoRow(AppLocalizations.of(context)!.buyerEmail, buyerEmail),
                          buildInfoRow(AppLocalizations.of(context)!.orderId, orderId),
                          buildInfoRow(AppLocalizations.of(context)!.status, status),
                          buildInfoRow(AppLocalizations.of(context)!.trackingNumber, trackingNumber),
                          buildInfoRow(AppLocalizations.of(context)!.shippingProvider, shippingProvider),
                          buildInfoRow(AppLocalizations.of(context)!.deliveryType, deliveryType),
                          buildInfoRow(AppLocalizations.of(context)!.deliveryOption, deliveryOption),
                          buildInfoRow(AppLocalizations.of(context)!.shippingFee, shippingFee),
                          buildInfoRow(AppLocalizations.of(context)!.totalAmount, totalAmount),
                          buildInfoRow(AppLocalizations.of(context)!.paymentMethod, paymentMethod),
                          buildInfoRow(AppLocalizations.of(context)!.paidTime, paidTime),
                          buildInfoRow(AppLocalizations.of(context)!.region, region),
                          buildInfoRow(AppLocalizations.of(context)!.shippingAddress, shippingAddress),

                          const Divider(),

                          // Items Section - Shopee style
                          Text(
                            '${AppLocalizations.of(context)!.items}($itemCount):',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 8),

                          if (lineItems.isNotEmpty)
                            ...lineItems.map((item) => _buildTikTokItemCard(item))
                          else
                            Text(AppLocalizations.of(context)!.noDataFound),

                          SizedBox(height: DSizes.spaceBtwItems),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 12.h, left: 16.w, right: 16.w),
                    child: CancelButton(height: DSizes.buttonHeight),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  } catch (e) {
    DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.failedToPick);
  }
}

// TikTok Item Card - Similar to Shopee
Widget _buildTikTokItemCard(Map<String, dynamic> item) {
  final productName = item['productName'] ?? 'No Data';
  final skuName = item['skuName'] ?? '-';
  final sellerSku = item['sellerSku'] ?? '-';
  final salePrice = item['salePrice']?.toString() ?? '0';
  final originalPrice = item['originalPrice']?.toString() ?? '0';
  final currency = item['currency'] ?? 'MYR';
  final imageUrl = item['skuImage'] ?? '';
  final trackingNumber = item['trackingNumber'] ?? '-';
  final shippingProvider = item['shippingProviderName'] ?? '-';
  final packageId = item['packageId']?.toString() ?? '-';

  return Card(
    margin: const EdgeInsets.symmetric(vertical: 6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl.isNotEmpty)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrl,
                  height: 120,
                  width: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 60),
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text(
            "${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.product}: ${fixUtf8(productName)}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.sku}: $skuName"),
          Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.sellerSku}: $sellerSku"),
          Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.price}: $salePrice $currency"),
          Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.originalPrice}: $originalPrice $currency"),
          Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.trackingNumber}: $trackingNumber"),
          Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.shippingProvider}: $shippingProvider"),
          Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.packageId}: $packageId"),
        ],
      ),
    ),
  );
}

Future<void> detailsDialogShopee(BuildContext context, dynamic order) async {
  try {
    final orderId = order['order_sn'] ?? '-';
    final status = order['order_status'] ?? '-';
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context)!.loadingOrderDetails),
          ],
        ),
      ),
    );

    // Fetch order details
    final orderDetail = await Network().getShopeeOrderDetails(orderId);

    // Close loading dialog
    Navigator.of(context).pop();

    if (orderDetail == null) {
      DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.noOrderDetailsFound);
      return;
    }

    final totalAmount = orderDetail['total_amount']?.toString() ?? '0';
    final currency = orderDetail['currency'] ?? '';
    final region = orderDetail['region'] ?? '-';
    final shippingFee = orderDetail['actual_shipping_fee']?.toString() ?? '0';
    final messageToSeller = orderDetail['message_to_seller'] ?? '-';

    // 🔹 Convert timestamps
    DateTime? epochToDate(int? e) => e != null ? DateTime.fromMillisecondsSinceEpoch(e * 1000) : null;

    final createdAt = epochToDate(orderDetail['create_time']);
    final updatedAt = epochToDate(orderDetail['update_time']);
    final shipByDate = epochToDate(orderDetail['ship_by_date']);

    // 🔹 Items & Address
    final List<dynamic> items = orderDetail['item_list'] ?? [];
    final address = orderDetail['recipient_address'] ?? {};

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Text(
                          AppLocalizations.of(context)!.shopeeOrderDetails,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(height: 16),
                      buildInfoRow(AppLocalizations.of(context)!.orderId, orderId),
                      buildInfoRow(AppLocalizations.of(context)!.status, status),
                      buildInfoRow(AppLocalizations.of(context)!.totalAmount, '$totalAmount $currency'),
                      buildInfoRow(AppLocalizations.of(context)!.shippingFee, '$shippingFee $currency'),
                      buildInfoRow(AppLocalizations.of(context)!.region, region),
                      buildInfoRow(
                          AppLocalizations.of(context)!.messageToSeller, messageToSeller.isNotEmpty ? messageToSeller : 'N/A'),
                      if (createdAt != null)
                        buildInfoRow(AppLocalizations.of(context)!.createdAt, DateFormat('yyyy-MM-dd HH:mm').format(createdAt)),
                      if (updatedAt != null)
                        buildInfoRow(AppLocalizations.of(context)!.updatedAt, DateFormat('yyyy-MM-dd HH:mm').format(updatedAt)),
                      if (shipByDate != null)
                        buildInfoRow(AppLocalizations.of(context)!.shipByDate, DateFormat('yyyy-MM-dd HH:mm').format(shipByDate)),
                      const Divider(),
                      if (address.isNotEmpty) ...[
                        Text(
                          AppLocalizations.of(context)!.recipientInfo,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        buildInfoRow(AppLocalizations.of(context)!.recipientName, address['name'] ?? '-'),
                        buildInfoRow(AppLocalizations.of(context)!.recipientPhone, address['phone'] ?? '-'),
                        buildInfoRow(AppLocalizations.of(context)!.recipientTown, address['town'] ?? '-'),
                        buildInfoRow(AppLocalizations.of(context)!.recipientDistrict, address['district'] ?? '-'),
                        buildInfoRow(AppLocalizations.of(context)!.recipientCity, address['city'] ?? '-'),
                        buildInfoRow(AppLocalizations.of(context)!.recipientState, address['state'] ?? '-'),
                        buildInfoRow(AppLocalizations.of(context)!.recipientZipcode, address['zipcode'] ?? '-'),
                        buildInfoRow(AppLocalizations.of(context)!.recipientFullAddress, address['full_address'] ?? '-'),
                        const Divider(),
                      ],
                      Text(
                        '${AppLocalizations.of(context)!.items}(${items.length}):',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      if (items.isNotEmpty)
                        ...items.map((item) => _buildShopeeItemCard(item))
                      else
                        Text(AppLocalizations.of(context)!.noDataFound),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: CancelButton(height: 40),
              ),
            ],
          ),
        ),
      ),
    );
  } catch (e, s) {
    debugPrint("⚠ Shopee detailsDialog error: $e\n$s");
    Navigator.of(context).pop(); // Close loading dialog if open
    DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.failedToLoadOrderDetails} Shopee ');
  }
}

Widget _buildShopeeItemCard(Map<String, dynamic> item) {
  final name = item['item_name'] ?? 'No Data';
  final model = item['model_name'] ?? '';
  final sku = item['model_sku'] ?? '-';
  final quantity = item['model_quantity_purchased']?.toString() ?? '0';
  final price = item['model_discounted_price']?.toString() ?? '0';
  final imageUrl = item['image_info']?['image_url'] ?? '';

  return Card(
    margin: const EdgeInsets.symmetric(vertical: 6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl.isNotEmpty)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrl,
                  height: 120,
                  width: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 60),
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.product}: $name",
              style: const TextStyle(fontWeight: FontWeight.bold)),
          if (model.isNotEmpty) Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.model}: $model"),
          Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.sku}: $sku"),
          Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.quantity}: $quantity"),
          Text("${AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!.price}: $price")
        ],
      ),
    ),
  );
}

Future<void> detailsDialogLazada(BuildContext context, dynamic order) async {
  try {
    final orderId = order['order_number']?.toString() ?? '-';

    List<dynamic> itemList = [];
    try {
      itemList = await Network().getLazadaOrderItems(orderId);
    } catch (e) {
      debugPrint("⚠ Error fetching Lazada item details: $e");
    }

    final status = (order['statuses'] != null && order['statuses'].isNotEmpty) ? order['statuses'][0] : '-';
    final warehouse = order['warehouse_code'] ?? '-';
    final paymentMethod = order['payment_method'] ?? '-';
    final voucherAmount = order['voucher']?.toString() ?? '0';
    final voucherSeller = order['voucher_seller']?.toString() ?? '0';
    final voucherPlatform = order['voucher_platform']?.toString() ?? '0';
    final voucherCode = order['voucher_code'] ?? '-';
    final itemsCount = order['items_count']?.toString() ?? '-';
    final giftOption = order['gift_option'] == true ? 'Yes' : 'No';
    final giftMessage = order['gift_message'] ?? '-';
    final remark = order['remarks'] ?? '-';
    final branchNumber = order['branch_number'] ?? '-';
    final nationalRegistration = order['national_registration_number'] ?? '-';
    final price = order['price']?.toString() ?? '0';
    final shippingFee = order['shipping_fee']?.toString() ?? '0';
    final originalShippingFee = order['shipping_fee_original']?.toString() ?? '0';
    final shippingFeeDiscountSeller = order['shipping_fee_discount_seller']?.toString() ?? '0';
    final shippingFeeDiscountPlatform = order['shipping_fee_discount_platform']?.toString() ?? '0';
    final taxCode = order['tax_code'] ?? '-';
    final createdAt = order['created_at'] ?? '-';
    final updatedAt = order['updated_at'] ?? '-';

    final address = order['address_shipping'] ?? {};
    final customerName = '${address['first_name'] ?? ''} ${address['last_name'] ?? ''}'.trim();
    final phone = address['phone'] ?? '-';
    final country = address['country'] ?? '-';
    final city = address['city'] ?? '-';
    final postCode = address['post_code'] ?? '-';
    final addressLine = address['address1'] ?? '-';

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                          child: Text(
                        AppLocalizations.of(context)!.lazadaOrderDetails,
                        style: Theme.of(context).textTheme.titleMedium,
                      )),
                      const SizedBox(height: 16),
                      buildInfoRow(AppLocalizations.of(context)!.orderId, orderId),
                      buildInfoRow(AppLocalizations.of(context)!.status, status),
                      buildInfoRow(AppLocalizations.of(context)!.warehouse, warehouse),
                      buildInfoRow(AppLocalizations.of(context)!.paymentMethod, paymentMethod),
                      buildInfoRow(AppLocalizations.of(context)!.voucherAmount, voucherAmount),
                      buildInfoRow(AppLocalizations.of(context)!.voucherSeller, voucherSeller),
                      buildInfoRow(AppLocalizations.of(context)!.voucherPlatform, voucherPlatform),
                      buildInfoRow(AppLocalizations.of(context)!.voucherCode, voucherCode),
                      buildInfoRow(AppLocalizations.of(context)!.itemsCount, itemsCount),
                      buildInfoRow(AppLocalizations.of(context)!.giftOption, giftOption),
                      buildInfoRow(AppLocalizations.of(context)!.giftMessage, giftMessage),
                      buildInfoRow(AppLocalizations.of(context)!.remark, remark),
                      buildInfoRow(AppLocalizations.of(context)!.branchNumber, branchNumber),
                      buildInfoRow(AppLocalizations.of(context)!.nationalRegistration, nationalRegistration),
                      const SizedBox(height: 10),
                      buildInfoRow(AppLocalizations.of(context)!.price, price),
                      buildInfoRow(AppLocalizations.of(context)!.shippingFee, shippingFee),
                      buildInfoRow(AppLocalizations.of(context)!.originalShippingFee, originalShippingFee),
                      buildInfoRow(AppLocalizations.of(context)!.shippingFeeDiscountSeller, shippingFeeDiscountSeller),
                      buildInfoRow(AppLocalizations.of(context)!.shippingFeeDiscountPlatform, shippingFeeDiscountPlatform),
                      buildInfoRow(AppLocalizations.of(context)!.taxCode, taxCode),
                      const SizedBox(height: 10),
                      buildInfoRow(AppLocalizations.of(context)!.customerName, customerName),
                      buildInfoRow(AppLocalizations.of(context)!.phone, phone),
                      buildInfoRow(AppLocalizations.of(context)!.country, country),
                      buildInfoRow(AppLocalizations.of(context)!.city, city),
                      buildInfoRow(AppLocalizations.of(context)!.postCode, postCode),
                      buildInfoRow(AppLocalizations.of(context)!.address, addressLine),
                      const SizedBox(height: 10),
                      buildInfoRow(AppLocalizations.of(context)!.createdAt, createdAt),
                      buildInfoRow(AppLocalizations.of(context)!.updatedAt, updatedAt),
                      const Divider(),
                      if (itemList.isNotEmpty) ...[
                        Text(AppLocalizations.of(context)!.items,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ...itemList.map((item) => _buildLazadaItemCard(item)),
                      ] else
                        Text(AppLocalizations.of(context)!.noDataFound),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: CancelButton(
                  height: 40,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  } catch (e, s) {
    debugPrint("⚠ Lazada detailsDialog error: $e\n$s");
    DSnackBar.errorSnackBar(title: '${AppLocalizations.of(context)!.failedToLoadOrderDetails} Lazada ');
  }
}

Widget _buildLazadaItemCard(Map<String, dynamic> item) {
  final productName = item['name'] ?? 'No Data';
  final sku = item['sku'] ?? 'No Data';
  final variation = item['variation'] ?? 'No Data';
  final modelName = item['model_name'] ?? 'No Data';
  final itemPrice = '${item['item_price'] ?? '0'} ${item['currency'] ?? ''}';
  final paidPrice = '${item['paid_price'] ?? '0'} ${item['currency'] ?? ''}';
  final originalPrice = '${item['original_price'] ?? '0'} ${item['currency'] ?? ''}';
  final quantity = item['quantity']?.toString() ?? 'No Data';
  final status = item['status'] ?? 'No Data';
  final trackingCode = item['tracking_code'] ?? 'No Data';
  final shipmentProvider =
      'Pickup: ${item['shipment_provider'] ?? 'No Data'}, Delivery: ${item['delivery_provider'] ?? 'No Data'}';
  final shippingType = item['shipping_type'] ?? 'No Data';
  final packageId = item['package_id'] ?? 'No Data';
  final itemNumber = item['order_item_id'] ?? 'No Data';
  final productUrl = item['product_detail_url'] ?? '';
  final imageUrl = item['product_main_image'] ?? '';
  final t = AppLocalizations.of(GlobalContext.navigatorKey.currentContext!)!;
  return Card(
    margin: const EdgeInsets.symmetric(vertical: 6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl.isNotEmpty)
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  imageUrl,
                  height: 120,
                  width: 120,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, size: 60),
                ),
              ),
            ),
          const SizedBox(height: 10),
          Text("${t.product}: $productName", style: const TextStyle(fontWeight: FontWeight.bold)),
          Text("${t.sku}: $sku"),
          Text("${t.variation}: $variation"),
          Text("${t.modelName}: $modelName"),
          Text("${t.itemPrice}: $itemPrice"),
          Text("${t.paidPrice}: $paidPrice"),
          Text("${t.originalPrice}: $originalPrice"),
          Text("${t.quantity}: $quantity"),
          Text("${t.status}: $status"),
          Text("${t.trackingCode}: $trackingCode"),
          Text("${t.shipmentProvider}: $shipmentProvider"),
          Text("${t.shippingType}: $shippingType"),
          Text("${t.packageId}: $packageId"),
          Text("${t.itemNumber}: $itemNumber"),
          const SizedBox(height: 4),
          if (productUrl.isNotEmpty)
            InkWell(
              onTap: () async {
                final uri = Uri.parse(productUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
              child: Text(
                t.productDetailUrl,
                style: TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
              ),
            ),
        ],
      ),
    ),
  );
}

Widget buildInfoRow(String title, String value) {
  return Column(
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Text(
              title,
              style: GlobalContext.navigatorKey.currentContext!.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
              maxLines: 2,
              softWrap: true,
            ),
          ),
          Expanded(
            flex: 5,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GlobalContext.navigatorKey.currentContext!.bodySmall,
              maxLines: 2,
            ),
          ),
        ],
      ),
      SizedBox(
        height: DSizes.spaceBtwItems,
      )
    ],
  );
}

Widget buildBottomBar(
  String? left,
  String? right, {
  VoidCallback? onLeft,
  VoidCallback? onRight,
}) {
  return Padding(
    padding: const EdgeInsets.all(8.0),
    child: Row(
      children: [
        if (left != null && left.isNotEmpty)
          Expanded(
            child: CancelButton(
              height: DSizes.buttonHeight,
              onPressed: onLeft,
              tittle: left,
            ),
          ),
        if (right != null && right.isNotEmpty) ...[
          SizedBox(width: 12.w),
          Expanded(
            child: PrimaryButton(
              height: DSizes.buttonHeight,
              onPressed: onRight ?? () {},
              tittleText: Text(
                right,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: TextStyle(
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

String fixUtf8(String text) {
  return utf8.decode(latin1.encode(text));
}

Widget buildBottomSheetOptionsForBTorWIFIForThermalOnline({
  required BuildContext context,
  required String type,
  required String dashboardRoute,
  required BaseProvider baseProvider,
  bool zapModel = false,
}) {
  return Column(
    children: [
      zapModel
          ? Container(
              margin: REdgeInsets.all(5),
              padding: REdgeInsets.all(5),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: Colors.white,
              ),
              child: ListTile(
                leading: Image.asset(
                  'assets/home/wifi.png',
                  width: 24.0,
                  height: 24.0,
                  color: DColors.primary,
                ),
                title: Text(
                  AppLocalizations.of(context)!.connectWiFi,
                  style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
                dense: true,
                trailing: GestureDetector(
                  onTap: () async {
                    await LocalData.saveLocalData<String>("isCheckWifiBluetoothSectionForThermal", "Wifi");
                    Navigator.pop(context);
                    showWifiSettingsBottomSheet(context, 'thermalDevice');
                  },
                  child: Container(
                    height: MediaQuery.of(context).size.height / 20,
                    width: MediaQuery.of(context).size.width / 4.5,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(6)),
                    child: Center(
                      child: Text(
                        AppLocalizations.of(context)!.connect,
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff004368)),
                      ),
                    ),
                  ),
                ),
              ),
            )
          : SizedBox.shrink(),
      SizedBox(width: DSizes.spaceBtwItems.w),
      Container(
        margin: REdgeInsets.all(5),
        padding: REdgeInsets.all(5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
        ),
        child: ListTile(
          leading: Image.asset(
            'assets/home/bt.png',
            width: 24.0,
            height: 24.0,
            color: DColors.primary,
          ),
          title: Text(AppLocalizations.of(context)!.connectBluetooth,
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          dense: true,
          trailing: GestureDetector(
            onTap: () async {
              await LocalData.saveLocalData<String>("isCheckWifiBluetoothSectionForThermal", "Bluetooth");
              var btName = await LocalData.getLocalData('thermalDeviceName');
              await BluetoothConstants.connectedDevice?.disconnect();
              Navigator.pop(context);
              PrimaryBottomSheet.showBottomSheet(
                context: context,
                isDismissible: false,
                widget: _connectedBottomWidget(
                  context: context,
                  bluetoothName: btName!,
                  baseProvider: baseProvider,
                ),
              );
            },
            child: Container(
              height: MediaQuery.of(context).size.height / 20,
              width: MediaQuery.of(context).size.width / 4.5,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xffF2F5F7), borderRadius: BorderRadius.circular(6)),
              child: Center(
                child: Text(
                  AppLocalizations.of(context)!.connect,
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff004368)),
                ),
              ),
            ),
          ),
        ),
      )
    ],
  );
}

String getTimezoneNameForRegion(String region) {
  switch (region.toUpperCase()) {
    case 'SG':
      return 'Asia/Singapore';
    case 'MY':
      return 'Asia/Kuala_Lumpur';
    case 'TH':
      return 'Asia/Bangkok';
    case 'VN':
      return 'Asia/Ho_Chi_Minh';
    case 'PH':
      return 'Asia/Manila';
    case 'ID':
      return 'Asia/Jakarta';
    case 'ID-B':
      return 'Asia/Makassar';
    case 'ID-P':
      return 'Asia/Jayapura';
    case 'TW':
      return 'Asia/Taipei';

    // East Asia
    case 'CN':
      return 'Asia/Shanghai';
    case 'HK':
      return 'Asia/Hong_Kong';
    case 'JP':
      return 'Asia/Tokyo';
    case 'KR':
      return 'Asia/Seoul';

    // South Asia
    case 'IN':
      return 'Asia/Kolkata';
    case 'BD':
      return 'Asia/Dhaka';
    case 'PK':
      return 'Asia/Karachi';
    case 'LK':
      return 'Asia/Colombo';

    // Middle East
    case 'AE':
      return 'Asia/Dubai';
    case 'SA':
      return 'Asia/Riyadh';
    case 'QA':
      return 'Asia/Qatar';

    // Europe
    case 'UK':
    case 'GB':
      return 'Europe/London';
    case 'DE':
      return 'Europe/Berlin';
    case 'FR':
      return 'Europe/Paris';
    case 'IT':
      return 'Europe/Rome';
    case 'ES':
      return 'Europe/Madrid';
    case 'RU':
      return 'Europe/Moscow';

    // Americas
    case 'US':
      return 'America/New_York';
    case 'US-C':
      return 'America/Chicago';
    case 'US-M':
      return 'America/Denver';
    case 'US-P':
      return 'America/Los_Angeles';
    case 'CA':
      return 'America/Toronto';
    case 'CA-P':
      return 'America/Vancouver';
    case 'BR':
      return 'America/Sao_Paulo';
    case 'MX':
      return 'America/Mexico_City';

    // Oceania
    case 'AU':
      return 'Australia/Sydney';
    case 'AU-C':
      return 'Australia/Adelaide';
    case 'AU-W':
      return 'Australia/Perth';
    case 'NZ':
      return 'Pacific/Auckland';

    default:
      return 'UTC';
  }
}

class RegionApiTimestamps {
  final int fromEpoch; // Unix seconds - for TikTok/Shopee
  final int toEpoch; // Unix seconds - for TikTok/Shopee
  final String fromIso; // ISO string - for Lazada
  final String toIso; // ISO string - for Lazada
  final DateTime fromUtc; // DateTime UTC
  final DateTime toUtc; // DateTime UTC
  final String region;
  final String timezone;

  RegionApiTimestamps({
    required this.fromEpoch,
    required this.toEpoch,
    required this.fromIso,
    required this.toIso,
    required this.fromUtc,
    required this.toUtc,
    required this.region,
    required this.timezone,
  });

  @override
  String toString() {
    return 'RegionApiTimestamps(\n'
        '  region: $region,\n'
        '  timezone: $timezone,\n'
        '  fromEpoch: $fromEpoch,\n'
        '  toEpoch: $toEpoch,\n'
        '  fromIso: $fromIso,\n'
        '  toIso: $toIso\n'
        ')';
  }
}

RegionApiTimestamps getApiTimestamps(String region, {DateTimeRange? dateRange}) {
  tz_data.initializeTimeZones();

  final regionUpper = region.toUpperCase();
  final timezone = getTimezoneNameForRegion(regionUpper);
  final location = tz.getLocation(timezone);
  final regionNow = tz.TZDateTime.now(location);

  DateTime fromDateUtc;
  DateTime toDateUtc;

  if (dateRange != null) {
    fromDateUtc = tz.TZDateTime(
      location,
      dateRange.start.year,
      dateRange.start.month,
      dateRange.start.day,
    ).toUtc();

    // End: beginning of next day after end date (00:00:00) in region → UTC
    final endDay = tz.TZDateTime(
      location,
      dateRange.end.year,
      dateRange.end.month,
      dateRange.end.day,
    ).add(const Duration(days: 1));
    toDateUtc = endDay.toUtc();
  } else {
    // Default: last 7 days
    // Start: 7 days ago at midnight in region → UTC
    final sevenDaysAgo = regionNow.subtract(const Duration(days: 7));
    fromDateUtc = tz.TZDateTime(
      location,
      sevenDaysAgo.year,
      sevenDaysAgo.month,
      sevenDaysAgo.day,
    ).toUtc();

    // End: current moment in region → UTC
    toDateUtc = regionNow.toUtc();
  }

  return RegionApiTimestamps(
    fromEpoch: fromDateUtc.millisecondsSinceEpoch ~/ 1000,
    toEpoch: toDateUtc.millisecondsSinceEpoch ~/ 1000,
    fromIso: fromDateUtc.toIso8601String(),
    toIso: toDateUtc.toIso8601String(),
    fromUtc: fromDateUtc,
    toUtc: toDateUtc,
    region: regionUpper,
    timezone: timezone,
  );
}

class TodayTimestamps {
  final DateTime start; // Start of today in region (local DateTime)
  final DateTime end; // End of today in region (local DateTime)
  final int startEpoch; // Unix seconds
  final int endEpoch; // Unix seconds

  TodayTimestamps({
    required this.start,
    required this.end,
    required this.startEpoch,
    required this.endEpoch,
  });
}

TodayTimestamps getTodayTimestamps(String region) {
  tz_data.initializeTimeZones();

  final timezone = getTimezoneNameForRegion(region);
  final location = tz.getLocation(timezone);
  final regionNow = tz.TZDateTime.now(location);

  final startOfDay = tz.TZDateTime(
    location,
    regionNow.year,
    regionNow.month,
    regionNow.day,
  );
  final endOfDay = startOfDay.add(const Duration(days: 1));

  return TodayTimestamps(
    start: DateTime(startOfDay.year, startOfDay.month, startOfDay.day),
    end: DateTime(endOfDay.year, endOfDay.month, endOfDay.day),
    startEpoch: startOfDay.millisecondsSinceEpoch ~/ 1000,
    endEpoch: endOfDay.millisecondsSinceEpoch ~/ 1000,
  );
}

String safeText(dynamic value) {
  if (value == null) return '';
  return fixUtf8(value.toString());
}

DateTime getStartOfDayForRegion(String region, [DateTime? date]) {
  tz_data.initializeTimeZones();
  final location = tz.getLocation(getTimezoneNameForRegion(region));
  final now = date ?? DateTime.now();
  final tzNow = tz.TZDateTime.from(now, location);
  return DateTime(tzNow.year, tzNow.month, tzNow.day);
}

DateTime getEndOfDayForRegion(String region, [DateTime? date]) {
  return getStartOfDayForRegion(region, date).add(const Duration(days: 1));
}
