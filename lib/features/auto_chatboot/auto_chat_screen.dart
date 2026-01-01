import 'dart:convert';

import 'package:com.grozziie.printer/features/auto_chatboot/auto_chat_provider.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../utility/local_storage/local_data.dart';
import 'global_chat_head.dart';
import 'global_state.dart';
import 'helper.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ChatScreen extends StatefulWidget {
  final ModuleType moduleType;

  const ChatScreen({super.key, required this.moduleType});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();
  final ScrollController scrollController = ScrollController();
  late final Future<String?> _userPhotoFuture;

  final urlRegex = RegExp(
    r'(https?://\S+|www\.\S+)',
    caseSensitive: false,
  );

  String? extractUrl(String text) {
    final match = urlRegex.firstMatch(text);
    return match?.group(0);
  }

  List<Map<String, dynamic>> parseMessageSegments(String text) {
    final urlRegex = RegExp(
      r'(https?://\S+|www\.\S+)',
      caseSensitive: false,
    );

    final matches = urlRegex.allMatches(text).toList();
    if (matches.isEmpty) {
      return [
        {"text": text, "isUrl": false}
      ];
    }

    List<Map<String, dynamic>> segments = [];
    int lastIndex = 0;

    for (var match in matches) {
      final url = match.group(0)!;

      /// text before this URL
      if (match.start > lastIndex) {
        segments.add({
          "text": text.substring(lastIndex, match.start),
          "isUrl": false,
        });
      }

      /// the URL itself
      segments.add({
        "text": url,
        "isUrl": true,
      });

      lastIndex = match.end;
    }

    /// text after last URL
    if (lastIndex < text.length) {
      segments.add({
        "text": text.substring(lastIndex),
        "isUrl": false,
      });
    }

    return segments;
  }

  @override
  void initState() {
    super.initState();
    _userPhotoFuture = LocalData.getLocalData<String>('photo');
    context.read<AutoChatProvider>().load(widget.moduleType);
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent + 30,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AutoChatProvider>(
      builder: (_, chat, __) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollToBottom();
        });
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              GlobalChatHead.show(context);
              Navigator.pop(context);
            }
          },
          child: Scaffold(
            appBar: AppBar(
              toolbarHeight: 40,
              backgroundColor: Colors.grey.shade100,
              elevation: 12,
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(10))),
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: DColors.primary),
                onPressed: () {
                  GlobalChatHead.show(context);
                  Navigator.pop(context);
                },
              ),
              title: Center(
                  child: Text(title(widget.moduleType), style: Theme.of(context).textTheme.titleMedium)),
            ),
            body: Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: chat.getMessages(widget.moduleType).length,
                    itemBuilder: (_, i) {
                      final msg = chat.getMessages(widget.moduleType)[i];
                      final isUser = msg.role == "user";
                      final segments = parseMessageSegments(msg.content);
                      final hasUrl = segments.any((s) => s["isUrl"] == true);

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                        child: Row(
                          mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            /// BOT ICON (LEFT)
                            if (!isUser)
                              Padding(
                                padding: const EdgeInsets.only(right: 6, top: 4),
                                child: CircleAvatar(
                                  radius: 15.h,
                                  backgroundColor: DColors.primary,
                                  child: Image.asset(
                                    imageForModule(widget.moduleType),
                                    width: 15.h,
                                    height: 15.h,
                                    fit: BoxFit.contain,
                                  ),
                                ),

                              ),

                            /// MESSAGE BUBBLE
                            ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: MediaQuery.of(context).size.width * 0.70,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(12),
                                margin: EdgeInsets.symmetric(horizontal: isUser ? 6 : 0),
                                decoration: BoxDecoration(
                                  color: isUser ? DColors.primary : DColors.primary.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: hasUrl
                                    ? RichText(
                                        text: TextSpan(
                                          children: segments.map((segment) {
                                            final text = segment["text"];
                                            final isUrl = segment["isUrl"];

                                            if (isUrl) {
                                              return TextSpan(
                                                text: text,
                                                style: TextStyle(
                                                  color: Colors.blue.shade800,
                                                  decoration: TextDecoration.underline,
                                                ),
                                                recognizer: TapGestureRecognizer()
                                                  ..onTap = () {
                                                    final url =
                                                        text.startsWith("http") ? text : "https://$text";
                                                    launchUrl(
                                                      Uri.parse(url),
                                                      mode: LaunchMode.externalApplication,
                                                    );
                                                  },
                                              );
                                            }
                                            return TextSpan(
                                              text: text,
                                              style: TextStyle(
                                                color: isUser ? Colors.white : Colors.black87,
                                              ),
                                            );
                                          }).toList(),
                                        ),
                                      )
                                    : Text(
                                        msg.content,
                                        style: TextStyle(
                                          color: isUser ? Colors.white : Colors.black87,
                                        ),
                                      ),
                              ),
                            ),

                            /// USER ICON (RIGHT)
                            if (isUser)
                              Padding(
                                padding: const EdgeInsets.only(left: 6, right: 8, top: 4),
                                child: FutureBuilder<String?>(
                                  future: _userPhotoFuture,
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState == ConnectionState.waiting) {
                                      return CircleAvatar(
                                        radius: 14,
                                        backgroundColor: Colors.grey.shade300,
                                      );
                                    }

                                    final userPhoto = snapshot.data;

                                    return CircleAvatar(
                                      radius: 14,
                                      backgroundImage: userPhoto != null && userPhoto.isNotEmpty
                                          ? MemoryImage(base64Decode(userPhoto))
                                          : const AssetImage('assets/images/profile.png') as ImageProvider,
                                    );
                                  },
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: controller,
                          minLines: 1,
                          maxLines: 5,
                          textInputAction: TextInputAction.newline,
                          decoration: InputDecoration(
                            hintText: AppLocalizations.of(context)!.askSomething,
                            contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.send),
                        onPressed: chat.isLoading(widget.moduleType)
                            ? null
                            : () {
                                final text = controller.text.trim();
                                if (text.isEmpty) return;

                                controller.clear();
                                chat.sendMessage(widget.moduleType, text);
                              },
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
