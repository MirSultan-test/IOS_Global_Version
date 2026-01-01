import 'package:com.grozziie.printer/features/authentication/security/views/verification.dart';
import 'package:com.grozziie.printer/utility/snackbar_toast/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import '../../../../route/route_name.dart';
import '../../../../utility/constants/colors.dart';
import '../../../../utility/constants/icon_string.dart';
import '../../../../utility/local_storage/local_data.dart';
import '../../../face_attendance_features/services/email_verification_service.dart';
import '../../../face_attendance_features/widgets/required_fields_help_dialog.dart';

class SecurityAndPassword extends StatefulWidget {
  // final String? alreadyAddAlternativeEmail;
  const SecurityAndPassword({super.key });

  @override
  State<SecurityAndPassword> createState() => _SecurityAndPasswordState();
}

class _SecurityAndPasswordState extends State<SecurityAndPassword> {
  final registerEmailTextEditingController = TextEditingController();
  final newEmailTextEditingController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    registerEmailTextEditingController.text = LocalData.userEmail;
    // if(widget.alreadyAddAlternativeEmail!=null) {
    //   newEmailTextEditingController.text = widget.alreadyAddAlternativeEmail!;
    // }
  }




  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context)!.verifyEmail,style: TextStyle(
          color: Colors.black.withOpacity(0.6),
          fontSize: 20.sp,
        ),),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              buildTextField(
                  AppLocalizations.of(context)!.registeredEmail,
                  registerEmailTextEditingController,
                  TextInputType.emailAddress,
                  enabled: false,
                  description: AppLocalizations.of(context)!.ifEmailIsValid

              ),
              buildTextField(
                AppLocalizations.of(context)!.enterEmailAddress,
                newEmailTextEditingController,
                TextInputType.emailAddress,
                description: AppLocalizations.of(context)!.ifYourRegisteredEmailisNotValid,
                // enabled: widget.alreadyAddAlternativeEmail==null?true:false,
              ),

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
              String alternativeEmail = newEmailTextEditingController.text.trim();
              _showConfirmationDialog(context,alternativeEmail: alternativeEmail.isNotEmpty);
            },
            label: Text(
              AppLocalizations.of(context)!.next,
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
        bool enabled = true,
        required String description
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
            enabled: enabled,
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
                return "${AppLocalizations.of(context)!.enterValidEmail}";
              }
              return null;
            },
          ),
          SizedBox(height: 5,),


          Text(
            description,
            style: TextStyle(
              fontSize: 12.sp,
              fontStyle: FontStyle.italic,
            ),
          )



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

  void _showConfirmationDialog(BuildContext context, {required bool alternativeEmail}) {
    bool isLoading = false; // Move this OUTSIDE the builder

    showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter DState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Avatar with question mark
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.blue.shade100,
                      ),
                      child: Center(
                        child: SvgPicture.asset(
                          DIcons.sure,
                          height: 30.sp,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Title text
                    Text(
                      '${AppLocalizations.of(context)!.wantToVerify }"${!alternativeEmail ? LocalData.userEmail : newEmailTextEditingController.text}"?',
                      style: TextStyle(
                        fontSize: Theme.of(context).textTheme.titleMedium?.fontSize,
                        fontWeight: Theme.of(context).textTheme.titleMedium?.fontWeight,
                        color: DColors.black,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),

                    // Description text
                    Text(
                      '${AppLocalizations.of(context)!.ifYouWantToVerify} ${alternativeEmail ? '${AppLocalizations.of(context)!.yourAlternative} ' : '${AppLocalizations.of(context)!.yourRegistered}'} ${AppLocalizations.of(context)!.emailClickOnVerify}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: Theme.of(context).textTheme.labelSmall?.fontSize,
                        fontWeight: Theme.of(context).textTheme.labelSmall?.fontWeight,
                        color: DColors.black.withOpacity(0.4),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Buttons
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Skip button
                        Expanded(
                          child: OutlinedButton(
                            onPressed: isLoading ? null : () => Navigator.of(context).pop(false),
                            style: OutlinedButton.styleFrom(
                              backgroundColor: DColors.primary.withOpacity(0.1),
                              foregroundColor: DColors.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child:  Text(AppLocalizations.of(context)!.skip),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Verify button
                        Expanded(
                          child: ElevatedButton(
                            onPressed: isLoading
                                ? null
                                : () async {
                              DState(() {
                                isLoading = true;
                              });

                              await sendCodeToThatEmail(
                                alternativeEmail: alternativeEmail,
                                alterEmail: alternativeEmail ? newEmailTextEditingController.text : null,
                              );

                              DState(() {
                                isLoading = false;
                              });

                            },
                            style: ElevatedButton.styleFrom(
                              elevation: 0,
                              backgroundColor: DColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                                side: BorderSide(width: 1, color: DColors.primary),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ).copyWith(
                              side: MaterialStateProperty.all(
                                BorderSide(width: 1, color: DColors.primary),
                              ),
                            ),
                            child: isLoading
                                ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                                :  Text(AppLocalizations.of(context)!.verify),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> sendCodeToThatEmail({required bool alternativeEmail, String? alterEmail}) async {
    if (alternativeEmail) {
      bool okay = await EmailVerificationService().addAlternateEmail(
        email: LocalData.userEmail,
        password: LocalData.password,
        alternateEmail: alterEmail!,
      );
      if (okay) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Verification(useEmail: alterEmail)),
        );
      }else
      {
        bool okay = await EmailVerificationService().resendVerification(
          email: alterEmail,
          password: LocalData.password,
        );
        if (okay) {
          print('okay : $okay');
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => Verification(useEmail: alterEmail)),
          );
        }
        else
        {
          Navigator.pop(context);
          Navigator.pop(context);
          DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.somethingWentWrong);
        }
      }
    } else {

      bool okay = await EmailVerificationService().resendVerification(
        email: LocalData.userEmail,
        password: LocalData.password,
      );
      if (okay) {
        print('okay : $okay');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Verification(useEmail: LocalData.userEmail)),
        );
      }
      else
      {
        Navigator.pop(context);
        DSnackBar.errorSnackBar(title: AppLocalizations.of(context)!.somethingWentWrong);
      }
    }
  }
}
