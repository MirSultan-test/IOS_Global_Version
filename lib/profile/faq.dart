import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../default/app_bar.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class FAQ extends StatefulWidget {
  static const String routeName = '/faqScreen';

  @override
  _FAQState createState() => _FAQState();
}

class _FAQState extends State<FAQ> {
  final List<Map<String, dynamic>> faqData = [
    {
      'question': 'How do I connect my printer to my computer?',
      'answer':
          'The method of connecting your printer to your computer will depend on the type of printer and computer you have. Some printers connect to your computer via a USB cable, while others can connect to your home network wirelessly.',
      'isExpanded': false
    },
    {
      'question': 'How do I load paper into my printer?',
      'answer': 'To load paper into your printer, follow these steps...',
      'isExpanded': false
    },
    {
      'question': 'What should I do if my printer isn\'t printing?',
      'answer':
          'If your printer isn\'t printing, you can try the following troubleshooting steps...',
      'isExpanded': false
    },
    {
      'question': 'How do I connect my printer to my computer?',
      'answer':
          'The method of connecting your printer to your computer will depend on the type of printer and computer you have. Some printers connect to your computer via a USB cable, while others can connect to your home network wirelessly.',
      'isExpanded': false
    },
    {
      'question': 'How do I load paper into my printer?',
      'answer': 'To load paper into your printer, follow these steps...',
      'isExpanded': false
    }
    // Add more FAQ entries
  ];

  final TextEditingController _questionController = TextEditingController();

  void _submitQuestion() {
    // setState(() {
    //   final newQuestion = _questionController.text;
    //   if (newQuestion.isNotEmpty) {
    //     faqData.add({
    //       'question': newQuestion,
    //       'answer': 'Answer not provided yet.',
    //       'isExpanded': false,
    //     });
    //     _questionController.clear();
    //   }
    // });
  }

  @override
  void dispose() {
    // TODO: implement dispose
    _questionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.fAQ, context),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Container(
                padding: REdgeInsets.all(16.0),
                child: ExpansionPanelList(
                  elevation: 1,
                  expandedHeaderPadding: REdgeInsets.all(0),
                  expansionCallback: (int index, bool isExpanded) {
                    setState(() {
                      faqData[index]['isExpanded'] = !isExpanded;
                    });
                  },
                  children:
                      faqData.map<ExpansionPanel>((Map<String, dynamic> faq) {
                    return ExpansionPanel(
                      headerBuilder: (BuildContext context, bool isExpanded) {
                        return ListTile(
                          title: Text(faq['question']),
                        );
                      },
                      body: Padding(
                        padding: REdgeInsets.symmetric(
                            horizontal: 16.0, vertical: 8.0),
                        child: Text(faq['answer']),
                      ),
                      isExpanded: faq['isExpanded'],
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          Padding(
            padding: REdgeInsets.all(16.0),
            child: TextField(
              controller: _questionController,
              maxLines: null, // Allow unlimited lines
              decoration: InputDecoration(
                hintText: AppLocalizations.of(context)!.enterYourQuestion,
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: REdgeInsets.symmetric(horizontal: 16.0),
            child: ElevatedButton(
              onPressed: _submitQuestion,
              child: Text(AppLocalizations.of(context)!.submitQuestion),
            ),
          ),
        ],
      ),
    );
  }
}
