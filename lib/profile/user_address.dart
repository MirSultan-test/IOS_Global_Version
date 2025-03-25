import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:com.grozziie.printer/profile/provider/user_provider.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../checkout/add_billing_address.dart';
import '../default/app_bar.dart';
import '../default/toaster.dart';
import 'model/address_model.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class UserAddress extends StatefulWidget {
  static const String routeName = '/addressPage';
  @override
  State<UserAddress> createState() => _UserAddressState();
}

class _UserAddressState extends State<UserAddress> {
  int selectedIndex = -1;
  TextEditingController fullNameController = TextEditingController();
  TextEditingController phoneNumberController = TextEditingController();
  TextEditingController stateAreaController = TextEditingController();
  TextEditingController postalCodeController = TextEditingController();
  TextEditingController detailedAddressController = TextEditingController();
  TextEditingController addressLabelController = TextEditingController();
  TextEditingController addressTypeController = TextEditingController();

  @override
  void dispose() {
    fullNameController.dispose();
    phoneNumberController.dispose();
    stateAreaController.dispose();
    postalCodeController.dispose();
    detailedAddressController.dispose();
    addressLabelController.dispose();
    addressTypeController.dispose();

    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var addresses = context.watch<UserProvider>().addresses;
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.allAddress, context),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          addresses.isNotEmpty
              ? Expanded(
                  child: ListView.builder(
                    itemCount: addresses.length,
                    itemBuilder: (context, index) {
                      return Card(
                        elevation: 5,
                        margin: REdgeInsets.all(8),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                    '${AppLocalizations.of(context)!.fullName}: ${addresses[index].fullName}\n'
                                    '${AppLocalizations.of(context)!.phoneNumber}: ${addresses[index].phoneNumber}\n'
                                    '${AppLocalizations.of(context)!.stateOrArea}: ${addresses[index].stateArea}\n'
                                    '${AppLocalizations.of(context)!.postalCode}: ${addresses[index].postalCode}\n'
                                    '${AppLocalizations.of(context)!.detailedAddress}: ${addresses[index].detailedAddress}\n'
                                    //'Address Label: ${addresses[index].addressLabel}\n'
                                    //'Address Type: ${addresses[index].addressType}',
                                    ),
                              ),
                              Expanded(
                                flex: 1,
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          AddBillingAddressScreen.routeName,
                                          arguments: AddressModel(
                                            id: addresses[index]
                                                .id, // Replace with the ID of the address you want to edit
                                            fullName: addresses[index]
                                                .fullName, // Replace with the full name
                                            phoneNumber: addresses[index]
                                                .phoneNumber, // Replace with the phone number
                                            stateArea: addresses[index]
                                                .stateArea, // Replace with the state/area
                                            postalCode: addresses[index]
                                                .postalCode, // Replace with the postal code
                                            detailedAddress: addresses[index]
                                                .detailedAddress, // Replace with the detailed address
                                            addressLabel:
                                                'Home', // Replace with the address label
                                            addressType: addresses[index]
                                                .addressType, // Replace with the address type (true or false)
                                          ),
                                        );
                                      },
                                    ),
                                    IconButton(
                                      onPressed: () {
                                        context
                                            .read<UserProvider>()
                                            .deleteAddress(int.parse(
                                                '${addresses[index].id}'));
                                        addresses.removeAt(index);
                                        setState(() {});
                                      },
                                      icon: Icon(
                                        Icons.delete,
                                        color: Colors.red.shade300,
                                      ),
                                    ),
                                    Container(
                                      width: 40.0, // Adjust the width as needed
                                      height:
                                          20.0, // Adjust the height as needed
                                      padding: const EdgeInsets.all(
                                          4.0), // Add padding for spacing
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(
                                            20.0), // Adjust the radius as needed
                                        color: addresses[index].addressType!
                                            ? Colors.green
                                            : Colors
                                                .grey, // Background color based on the switch state
                                      ),
                                      child: Switch(
                                        value: addresses[index].addressType!,
                                        onChanged: (value) async {
                                          // Create the data to send to the server
                                          var data = {
                                            "id": addresses[index].id,
                                            "fullName":
                                                addresses[index].fullName,
                                            "phoneNumber":
                                                addresses[index].phoneNumber,
                                            "stateArea":
                                                addresses[index].stateArea,
                                            "postalCode":
                                                addresses[index].postalCode,
                                            "detailedAddress": addresses[index]
                                                .detailedAddress,
                                            "addressLabel": 'Home',
                                            "addressType": value,
                                          };

                                          // Try to update the server
                                          final success = await context
                                              .read<UserProvider>()
                                              .updateUserAddress(data);

                                          if (success) {
                                            Toaster.success(
                                                AppLocalizations.of(context)!
                                                    .addressAddedSuccessful);
                                            setState(() async {
                                              // Update the state of all switches
                                              for (int i = 0;
                                                  i < addresses.length;
                                                  i++) {
                                                addresses[i].addressType =
                                                    (i == index)
                                                        ? value
                                                        : false;

                                                var data = {
                                                  "id": addresses[i].id,
                                                  "fullName":
                                                      addresses[i].fullName,
                                                  "phoneNumber":
                                                      addresses[i].phoneNumber,
                                                  "stateArea":
                                                      addresses[i].stateArea,
                                                  "postalCode":
                                                      addresses[i].postalCode,
                                                  "detailedAddress":
                                                      addresses[i]
                                                          .detailedAddress,
                                                  "addressLabel": 'Home',
                                                  "addressType":
                                                      addresses[i].addressType =
                                                          (i == index)
                                                              ? value
                                                              : false,
                                                };

                                                await context
                                                    .read<UserProvider>()
                                                    .updateUserAddress(data);
                                              }
                                            });
                                          } else {
                                            Toaster.error(
                                                AppLocalizations.of(context)!
                                                    .addressAddedFailed);
                                          }
                                        },
                                        activeColor: Colors.white,
                                      ),
                                    )
                                  ],
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                )
              : Center(
                  child: Padding(
                  padding: REdgeInsets.symmetric(vertical: 40),
                  child: Text(AppLocalizations.of(context)!.noAddressFound),
                )),
          Padding(
            padding: REdgeInsets.all(16.0),
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, '/addNewBillingAddress');
              },
              child: Text(AppLocalizations.of(context)!.addAddress),
            ),
          ),
        ],
      ),
    );
  }
}
