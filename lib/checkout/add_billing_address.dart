import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../default/app_bar.dart';
import '../default/toaster.dart';
import '../profile/model/address_model.dart';
import '../profile/provider/user_provider.dart';
import '../userDataModel/UserData.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../utility/constants.dart';

class AddBillingAddressScreen extends StatefulWidget {
  static const String routeName = '/addBillingAddress';
  final AddressModel? addressModel; // Accept an optional AddressModel

  const AddBillingAddressScreen({Key? key, this.addressModel}) : super(key: key);

  @override
  State<AddBillingAddressScreen> createState() =>
      _AddBillingAddressScreenState();
}

class _AddBillingAddressScreenState extends State<AddBillingAddressScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController stateController = TextEditingController();
  final TextEditingController zipController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();

  bool isSwitched = false;

  bool isEditing = false;

  @override
  void dispose() {
    nameController.dispose();
    stateController.dispose();
    zipController.dispose();
    addressController.dispose();
    mobileController.dispose();

    // TODO: implement dispose
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    // Initialize text controllers with values from addressModel if provided
    if (widget.addressModel != null) {
      nameController.text = widget.addressModel!.fullName ?? '';
      stateController.text = widget.addressModel!.stateArea ?? '';
      zipController.text = widget.addressModel!.postalCode ?? '';
      addressController.text = widget.addressModel!.detailedAddress ?? '';
      mobileController.text = widget.addressModel!.phoneNumber ?? '';
      isSwitched = widget.addressModel!.addressType ?? false;
    }
  }

  void addAddress() async {
    if (nameController.text.isNotEmpty &&
        stateController.text.isNotEmpty &&
        zipController.text.isNotEmpty &&
        addressController.text.isNotEmpty &&
        mobileController.text.isNotEmpty) {
      // Validation passed, proceed with adding the address
      var data = {
        "userId": UserData.userId,
        "addresses": [
          {
            "fullName": nameController.text,
            "phoneNumber": mobileController.text,
            "postalCode": zipController.text,
            "stateArea": stateController.text,
            "detailedAddress": addressController.text,
            "addressLabel": "Home",
            "addressType": isSwitched
          }
        ]
      };

      var res = await context.read<UserProvider>().addAddress(data);
      if (res) {
        Toaster.success(AppLocalizations.of(context)!.addressAddedSuccessful);
        Navigator.pop(context);
        setState(() {});
      }
    } else {
      Toaster.error(AppLocalizations.of(context)!.fillInAllField);
    }
  }

  void updateAddress() async {
    var data = {
      "id": widget.addressModel!.id,
      "fullName": nameController.text,
      "phoneNumber": mobileController.text,
      "stateArea": stateController.text,
      "postalCode": zipController.text,
      "detailedAddress": addressController.text,
      "addressLabel": "Home",
      "addressType": isSwitched
    };

    var res = await context.read<UserProvider>().updateUserAddress(data);

    if (res) {
      Navigator.pop(context);
      setState(() {});
    } else {
      Toaster.error(AppLocalizations.of(context)!.fillInAllField);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //resizeToAvoidBottomInset: false,
      appBar: appBar2(AppLocalizations.of(context)!.addBillingAddress, context),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  AppLocalizations.of(context)!.fullName,
                  style: txtHeadlineStyle,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: nameController,
                  decoration:  InputDecoration(
                    hintText: AppLocalizations.of(context)!.enterYourFullName,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  AppLocalizations.of(context)!.contactNumber,
                  style: txtHeadlineStyle,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: mobileController,
                  keyboardType: TextInputType.phone,
                  decoration:  InputDecoration(
                    hintText: AppLocalizations.of(context)!.enterYourMobileNumber,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  AppLocalizations.of(context)!.stateOrArea,
                  style: txtHeadlineStyle,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: stateController,
                  keyboardType: TextInputType.streetAddress,
                  decoration:  InputDecoration(
                    hintText: AppLocalizations.of(context)!.stateOrArea,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  AppLocalizations.of(context)!.postalCode,
                  style: txtHeadlineStyle,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: zipController,
                  keyboardType: TextInputType.number,
                  decoration:  InputDecoration(
                    hintText: AppLocalizations.of(context)!.enterYourPostalCode,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Text(
                  AppLocalizations.of(context)!.fullAddress,
                  style: txtHeadlineStyle,
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: TextField(
                  controller: addressController,
                  keyboardType: TextInputType.multiline,
                  minLines: 4, // Minimum number of lines
                  maxLines: null, // Unlimited lines
                  decoration:  InputDecoration(
                    hintText: AppLocalizations.of(context)!.enterYourFullAddress,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Padding(
                    padding: REdgeInsets.all(8.0),
                    child: Text(
                      AppLocalizations.of(context)!.defaultBillingAddress,
                      style: txtHeadline2Style,
                    ),
                  ),
                  Container(
                    width: 50.0, // Adjust the width as needed
                    height: 30.0, // Adjust the height as needed
                    padding:
                        const EdgeInsets.all(4.0), // Add padding for spacing
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                          20.0), // Adjust the radius as needed
                      color: isSwitched
                          ? Colors.green
                          : Colors
                              .grey, // Background color based on the switch state
                    ),
                    child: Switch(
                      value: isSwitched,
                      onChanged: (value) {
                        setState(() {
                          isSwitched = value;
                        });
                      },
                      activeColor: Colors.white,
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Center(
                  child: widget.addressModel != null
                      ? ElevatedButton(
                          onPressed: () {
                            updateAddress();
                            setState(() {});
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 80, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child:  Text(
                            AppLocalizations.of(context)!.update,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w500),
                          ),
                        )
                      : ElevatedButton(
                          onPressed: () {
                            addAddress();
                          },
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 80, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child:  Text(
                            AppLocalizations.of(context)!.save,
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w500),
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
