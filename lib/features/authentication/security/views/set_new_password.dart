import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../utility/constants/colors.dart';
import '../../../../utility/constants/icon_string.dart';
import '../../../face_attendance_features/widgets/required_fields_help_dialog.dart';

class SetNewPassword extends StatefulWidget {
  SetNewPassword({super.key});

  @override
  State<SetNewPassword> createState() => _SetNewPasswordState();
}

class _SetNewPasswordState extends State<SetNewPassword> {
  final passwordContontroller = TextEditingController();

  final confirmPasswordContontroller = TextEditingController();
  bool _obscureText1 = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Verification',style: TextStyle(
          color: Colors.black.withOpacity(0.6),
          fontSize: 20.sp,
        ),),
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(

            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Spacer(flex: 1,),
              CircleAvatar(
                  backgroundColor: DColors.primary.withOpacity(0.1),
                  radius: 80.h,
                  child: SvgPicture.asset(
                    DIcons.newPassword_icon,
                    height: 100.h,
                  )),
              SizedBox(height: 10.h,),
              Text('Set New Password',style: TextStyle(fontWeight: FontWeight.bold,fontSize: 16.sp,color: DColors.primary,),),
              SizedBox(height: 30,),
              buildTextField(
                  "New Password",
                  passwordContontroller,
                  TextInputType.text,
                  isRequired: true,
              ),
              buildTextField(
                  "Confirm Password",
                  confirmPasswordContontroller,
                  TextInputType.text,
                  isRequired: true
              ),
              Spacer(flex: 2,),

            ],
          ),
        ),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(12.0),
        child: SizedBox(
          width: double.infinity,
          height: 48.h,
          child: ElevatedButton.icon(
            onPressed:(){
              Navigator.pop(context);

            },
            label: Text(
              "Set Password",
              style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF004368),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.w),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildTextField(
      String label,
      TextEditingController controller,
      TextInputType textInputType, {
        String? prefix,
        String? hintText,
        bool? isRequired = false,
      }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: DColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (isRequired == true) ...[
                SizedBox(width: 2),
                InkWell(
                  onTap: showRequiredFieldsHelp,
                  child: Text(
                    '*',
                    style: TextStyle(
                      fontSize: 18.sp,
                      color: Color(0xFFC90033),
                      fontWeight: FontWeight.bold,
                    ),

                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 5),
          TextFormField(
            readOnly: (label == 'ID' || label == 'Salary') ? true : false,
            style: TextStyle(
              fontSize: 12.sp,
              color: DColors.fBlack,
            ),
            maxLength: (label == 'Contact Number') ? 11 : null,
            controller: controller,
            keyboardType: textInputType,
            obscureText: _obscureText1,

            decoration: InputDecoration(
              counterText: '',
              hintText: hintText ?? label,
              prefixText: prefix,
              hintStyle: TextStyle(fontSize: 12.sp, color: DColors.grey),
              floatingLabelBehavior: FloatingLabelBehavior.never,
              labelStyle: TextStyle(
                fontSize: 12.sp,
                color: Colors.black.withOpacity(0.6),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureText1 ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                ),
                color: DColors.primary,
                onPressed: () {
                  setState(() {
                    _obscureText1 = !_obscureText1; // toggle visibility
                  });
                },
              ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(color: Colors.grey.shade400),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: const BorderSide(color: Color(0x66004368)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(color: DColors.primary),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(9),
                borderSide: BorderSide(color: Color(0xFFC90033)),
              ),
            ),

            validator: (value) {
              if (isRequired == true && (value == null || value.trim().isEmpty)) {
                return "$label required";
              }
              if (label == 'Contact Email' &&value!=null&&value.isNotEmpty&&
                  !RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$')
                      .hasMatch(value!.trim())) {
                return "Enter a valid email address";
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  void showRequiredFieldsHelp() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const RequiredFieldsHelpDialog();
      },
    );
  }
}
InputDecoration otpInputDecoration() {
  return InputDecoration(
    counterText: '',
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: const BorderSide(color: Colors.white),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: const BorderSide(color: Colors.white),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14.r),
      borderSide: const BorderSide(color: Colors.white, width: 1.5),
    ),
    contentPadding: EdgeInsets.zero,
  );
}
