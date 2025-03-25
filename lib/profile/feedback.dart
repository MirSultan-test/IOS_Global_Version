import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/utility/constants.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class FeedbackScreen extends StatefulWidget {
  static const String routeName = '/feedbackScreen';
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final TextEditingController suggestionController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController nameController = TextEditingController();

  List<XFile> selectedImages = [];

  void _submitFeedback() {
    // Implement your logic to handle the feedback submission
    final suggestion = suggestionController.text;
    final email = emailController.text;
    final name = nameController.text;

    List<XFile> selectedImages = [];

    // Process and print the collected data
    // print('Suggestion: $suggestion');
    // print('Email: $email');
    // print('Name: $name');

    // Clear the input fields
    suggestionController.clear();
    emailController.clear();
    nameController.clear();
    setState(() {
      selectedImages.clear(); // Clear the selected images
    });

    // You can also navigate back or show a success message
  }

  Future<void> _selectImages() async {
    final imagePicker = ImagePicker();
    try {
      final pickedImages = await imagePicker.pickMultiImage(
        maxHeight: 800,
        maxWidth: 800,
        imageQuality: 80,
      );

      if (pickedImages != null) {
        setState(() {
          selectedImages = pickedImages;
        });
      }
    } catch (e) {
      //print('Error selecting images: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: appBar2(AppLocalizations.of(context)!.feedback, context),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: REdgeInsets.all(8.0),
              child: Text(
                AppLocalizations.of(context)!.questionsAndSuggestions,
                style: txtHeadlineStyle,
              ),
            ),
            Padding(
              padding: REdgeInsets.all(8.0),
              child: TextField(
                controller: suggestionController,
                maxLines: null, // Allow unlimited lines
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.pleaseDescribeProblem,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                AppLocalizations.of(context)!.emailOrMobileNumber,
                style: txtHeadlineStyle,
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: emailController,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!
                      .pleaseEnterYourEmailOrMobile,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: REdgeInsets.all(8.0),
              child: Text(
                AppLocalizations.of(context)!.orderName,
                style: txtHeadlineStyle,
              ),
            ),
            Padding(
              padding: REdgeInsets.all(8.0),
              child: TextField(
                controller: nameController,
                decoration: InputDecoration(
                  hintText: AppLocalizations.of(context)!.inputYourOrderNumber,
                  border: const OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: REdgeInsets.all(8.0),
              child: Text(AppLocalizations.of(context)!.pictureSupplement),
            ),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _selectImages,
                icon: const Icon(Icons.image),
                label: Text(AppLocalizations.of(context)!.chooseImages),
                style: ElevatedButton.styleFrom(
                  primary: Colors.grey.shade600,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: selectedImages.map((image) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Image.file(
                    File(image.path),
                    height: 100,
                    width: 100,
                    fit: BoxFit.cover,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Center(
              child: ElevatedButton(
                onPressed: _submitFeedback,
                style: ElevatedButton.styleFrom(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  AppLocalizations.of(context)!.submit,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
