import 'package:flutter/material.dart';
import 'package:com.grozziie.printer/default/app_bar.dart';
import 'package:com.grozziie.printer/utility/constants.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class MyDocument extends StatefulWidget {
  static const String routeName = '/documentScreen';
  const MyDocument({super.key});

  @override
  State<MyDocument> createState() => _MyDocumentState();
}

class _MyDocumentState extends State<MyDocument> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar2(AppLocalizations.of(context)!.myDocuments, context),
      body: Column(
        children: [
          ListTile(
            title: Text(
              AppLocalizations.of(context)!.documentName,
              style: txtHeadlineStyle,
            ),
            trailing: Text(
              AppLocalizations.of(context)!.time,
              style: txtHeadlineStyle,
            ),
          ),
          //listview on here
          Expanded(
            child: ListView.builder(
              itemCount: 10, // Replace with the actual number of items
              itemBuilder: (context, index) {
                return generateListTile(index);
              },
            ),
          )
        ],
      ),
    );
  }

  ListTile generateListTile(int index) {
    return ListTile(
      title: Text('${AppLocalizations.of(context)!.document} $index'),
      trailing: Text('${index + 1} '), // Replace with your trailing data
    );
  }
}
