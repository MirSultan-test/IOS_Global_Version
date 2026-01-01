
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../widgets/bluetooth_device_card.dart';
import '../../widgets/confirm_password_dialog.dart';
import '../../widgets/input_password_dialog.dart';
import 'device_search_screen.dart';

class BluetoothDeviceList extends StatefulWidget {
  List<ScanResult>? scanResults;

  BluetoothDeviceList({super.key,  this.scanResults});

  @override
  State<BluetoothDeviceList> createState() => _BluetoothDeviceListState();
}

class _BluetoothDeviceListState extends State<BluetoothDeviceList> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: AppBar(

        leading: IconButton(
          icon: SvgPicture.asset("assets/icons/face_attendance/back.svg", height: 20.h),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title:  Text("${AppLocalizations.of(context)?.connectDevice}",style: TextStyle(

          color: Colors.black.withOpacity(0.6),
        ),),
        centerTitle: true,
        actions: [
          IconButton(
            icon: SvgPicture.asset("assets/icons/face_attendance/reload.svg", height: 20.h),

            onPressed: () {
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=>DeviceSearchScreen()));
            },
          ),
        ],
      ),
      body:
      widget.scanResults!.isEmpty
          ? Center(child: Text('${AppLocalizations.of(context)?.noDevicesFound}'))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: widget.scanResults!.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: bluetoothDeviceCard(

              name: widget.scanResults![index].advertisementData.localName.isEmpty?"${AppLocalizations.of(context)?.unknown}":widget.scanResults![index].advertisementData.localName.toString(),
              mac:
              widget.scanResults![index].device.remoteId
                  .toString(),
              isConnected: widget.scanResults![index].device.isConnected,
              onTap: () {
                // widget.scanResults[index].device.connect();


                showDialog(
                  context: context,
                  builder:
                      (context) =>
                  widget.scanResults![index].device.isConnected
                      ? InputPasswordDialog()
                      : ConfirmPasswordDialog(),
                );
              },
            ),
          );
        },
      ),
    );
  }
}