import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:com.grozziie.printer/chat_final/model/chat_model.dart';
import 'package:com.grozziie.printer/chat_final/video_player.dart';
import 'package:com.grozziie.printer/default/toaster.dart';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:provider/provider.dart';
import 'package:com.grozziie.printer/chat_final/provider/chat_provider.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import '../userDataModel/UserData.dart';
import 'ReplyCard.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

class ChatScreen extends StatefulWidget {
  static const routeName = '/chatScreen';
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController textController = TextEditingController();
  ScrollController scrollController = ScrollController();
  FocusNode textFocusNode = FocusNode();
  File? selectedImageFile;
  File? selectedVideoFile;
  VideoPlayerController? controller;

  @override
  void initState() {
    super.initState();
    scrollController = ScrollController();
    getDataFromServer();
    context.read<ChatProvider>().connectWebSocket();
  }

  Future<void> getDataFromServer() async {
    await context.read<ChatProvider>().loadChatList();
    //Delay the scroll to the bottom using the WidgetsBinding
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      if (context.read<ChatProvider>().chatList.isNotEmpty) {
        scrollToBottom();
      }
    });
  }

  void scrollToBottom() {
    scrollController.animateTo(
      scrollController.position.maxScrollExtent + 150,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
    );
  }

  @override
  void dispose() async {
    context.read<ChatProvider>().disconnectWebSocket();
    context.read<ChatProvider>().clearServiceId();
    textController.dispose();
    scrollController.dispose();
    controller?.dispose();
    super.dispose();
  }

  Future<void> _generateVideoThumbnail(int index, String videoMessage) async {
    final thumbnail = await VideoThumbnail.thumbnailData(
      video: videoMessage,
      imageFormat: ImageFormat.PNG,
      maxWidth: 120,
      quality: 100,
    );
    context.read<ChatProvider>().videoThumbnails[index] = thumbnail;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ChatProvider>(
      builder: (context, chatProvider, child) {
        var messages = chatProvider.chatList;
        var userId = int.parse(UserData.userId);

        // Call your function when chatList changes
        if (messages.isNotEmpty && scrollController.hasClients) {
          scrollToBottom();
        }

        return WillPopScope(
          onWillPop: () async {
            context.read<ChatProvider>().disconnectWebSocket();
            context.read<ChatProvider>().clearServiceId();
            return true;
          },
          child: Scaffold(
            backgroundColor: Colors.grey.shade100,
            appBar: AppBar(
              elevation: 0,
              automaticallyImplyLeading: false,
              //backgroundColor: Colors.,
              flexibleSpace: SafeArea(
                child: Container(
                  padding: EdgeInsets.only(right: 16.w),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () {
                          context.read<ChatProvider>().disconnectWebSocket();
                          context.read<ChatProvider>().clearServiceId();
                          Navigator.pop(context);
                        },
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Colors.white,
                        ),
                      ),
                      SizedBox(
                        width: 2.w,
                      ),
                      CircleAvatar(
                        backgroundImage: (UserData.photo.isNotEmpty)
                            ? MemoryImage(Uint8List.fromList(
                            base64.decode(UserData.photo)))
                            : const AssetImage('assets/images/profile.png')
                        as ImageProvider<Object>,
                        radius: 20.r,
                      ),
                      SizedBox(
                        width: 12.w,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              UserData.userName,
                              style: TextStyle(
                                fontSize: 16.sp,
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                messages.isNotEmpty
                    ? Expanded(
                  child: ListView.builder(
                    controller: scrollController,
                    itemCount: messages.length,
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      var message = messages[index];
                      var isSentByUser = message.sentBy == userId;
                      String fileType = '';

                      if (message.msgType == "file") {
                        fileType = detectFileType(message.fileName!);
                      }
                      return Container(
                        padding: REdgeInsets.only(
                            left: isSentByUser ? 50.w : 10.w,
                            right: isSentByUser ? 10.w : 50.w,
                            top: 10.h,
                            bottom: 10.h),
                        child: Row(
                          mainAxisAlignment: isSentByUser
                              ? MainAxisAlignment.end
                              : MainAxisAlignment.start,
                          children: [
                            if (!isSentByUser)
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.grey.shade200,
                                ),
                                padding: REdgeInsets.all(1.w),
                                margin: REdgeInsets.only(bottom: 28),
                                child: Container(
                                  width: 18.w,
                                  height: 18.h,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      Icons.person,
                                      size: 15,
                                      color: Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            SizedBox(width: 2.w),
                            Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.only(
                                  topLeft: isSentByUser
                                      ? Radius.circular(10.w)
                                      : const Radius.circular(0),
                                  topRight: isSentByUser
                                      ? const Radius.circular(0)
                                      : Radius.circular(10.w),
                                  bottomLeft: Radius.circular(10.w),
                                  bottomRight: Radius.circular(10.w),
                                ),
                                color: isSentByUser
                                    ? Theme.of(context)
                                    .primaryColor
                                    .withOpacity(0.05)
                                    : Colors.white,
                              ),
                              padding: EdgeInsets.all(2.w),
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  if (message.msgType == "text")
                                    GestureDetector(
                                      onTap: () {},
                                      child: Column(
                                        children: [
                                          ReplyCard(
                                              message: message.message!,
                                              time: message.timestamp!),
                                          if (chatProvider
                                              .uploadStatus[index])
                                            const SizedBox
                                                .shrink() // Empty SizedBox when uploadStatus is true
                                          else
                                            AnimatedSwitcher(
                                              duration: const Duration(
                                                  milliseconds: 500),
                                              child: chatProvider
                                                  .retryMap[
                                              index] ==
                                                  true
                                                  ? TextButton(
                                                onPressed:
                                                    () async {
                                                  if (chatProvider
                                                      .disableResend) {
                                                    return;
                                                  }
                                                  chatProvider
                                                      .disableResend =
                                                  true;
                                                  chatProvider
                                                      .retryMap[
                                                  index] = false;
                                                  chatProvider
                                                      .uploadStatus
                                                      .removeAt(
                                                      index);
                                                  chatProvider
                                                      .reduceOneAfterIndex(
                                                      message.sentId
                                                      as int);
                                                  chatProvider
                                                      .message_sentId
                                                      .remove((message
                                                      .sentId!)
                                                  as int);

                                                  chatProvider
                                                      .retryMap
                                                      .remove(
                                                      index);
                                                  chatProvider
                                                      .retryMap =
                                                      chatProvider
                                                          .updateKeys(
                                                          chatProvider
                                                              .retryMap);

                                                  await chatProvider
                                                      .chatRequest();
                                                  final List<String>
                                                  textChunks =
                                                  [];
                                                  textChunks.add(
                                                      message
                                                          .message!);
                                                  if (chatProvider
                                                      .customerServiceId ==
                                                      'offline') {
                                                    return;
                                                  }
                                                  chatProvider
                                                      .chatList
                                                      .remove(
                                                      message);
                                                  //setState(() {});
                                                  await chatProvider
                                                      .sendMessageText(
                                                      textChunks,
                                                      "text");
                                                },
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                        Icons.error,
                                                        color: Colors
                                                            .red),
                                                    const SizedBox(
                                                        width:
                                                        4), // Adjust the spacing between icon and text
                                                    Text(
                                                        '${AppLocalizations.of(context)!.sendingFailed} \n ${AppLocalizations.of(context)!.retry}',
                                                        style: const TextStyle(
                                                            color: Colors
                                                                .red)),
                                                  ],
                                                ),
                                              )
                                                  : const CircularProgressIndicator(),
                                            ),
                                        ],
                                      ),
                                    ),
                                  if (message.msgType == "image")
                                    GestureDetector(
                                      onTap: () {
                                        _showImageDialog(
                                            message.message.toString());
                                      },
                                      child: Column(
                                        children: [
                                          Image.memory(
                                            convertBase64ToUint8List(
                                              message.message.toString(),
                                            )!,
                                            height: 120.h,
                                            width: 120.w,
                                            fit: BoxFit.fitWidth,
                                          ),
                                          SizedBox(height: 5.h),
                                          if (chatProvider
                                              .uploadStatus[index])
                                            const SizedBox
                                                .shrink() // Empty SizedBox when uploadStatus is true
                                          else
                                            AnimatedSwitcher(
                                              duration: const Duration(
                                                  milliseconds: 500),
                                              child: chatProvider
                                                  .retryMap[
                                              index] ==
                                                  true
                                                  ? TextButton(
                                                onPressed: () {

                                                  resend(
                                                      chatProvider,
                                                      index,
                                                      message,
                                                      "image",
                                                      "N/A");
                                                },
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .error, // Replace with the desired icon
                                                      color: Colors
                                                          .red,
                                                    ),
                                                    const SizedBox(
                                                        width:
                                                        4), // Adjust the spacing between icon and text
                                                    Text(
                                                      '${AppLocalizations.of(context)!.sendingFailed} \n ${AppLocalizations.of(context)!.retry}',
                                                      style:
                                                      const TextStyle(
                                                        color: Colors
                                                            .red,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                                  : const CircularProgressIndicator(),
                                            ),
                                        ],
                                      ),
                                    ),
                                  if (message.msgType == "video")
                                    GestureDetector(
                                      onTap: () async {
                                        final Uint8List? videoData =
                                        convertBase64ToUint8List(
                                            message.message
                                                .toString());

                                        final directory =
                                        await getApplicationDocumentsDirectory();

                                        final tempVideoFile = File(
                                            '${directory.path}/temporary_video.mp4');

                                        tempVideoFile.writeAsBytesSync(
                                            videoData!.toList());

                                        final controller =
                                        VideoPlayerController.file(
                                            tempVideoFile);
                                        showDialog(
                                          context: context,
                                          builder: (context) {
                                            return VideoPlayerDialog(
                                                controller: controller);
                                          },
                                        );
                                        controller.initialize().then((_) {
                                          controller.play();
                                        });
                                      },
                                      child: Column(
                                        children: [
                                          // Display the video thumbnail
                                          Stack(
                                            children: [
                                              (chatProvider.videoThumbnails[
                                              index]) !=
                                                  null
                                                  ? Image.memory(
                                                  context
                                                      .read<
                                                      ChatProvider>()
                                                      .videoThumbnails[
                                                  index]!,
                                                  height: 120.h,
                                                  width: 120.w,
                                                  fit:
                                                  BoxFit.fitWidth)
                                                  : Icon(
                                                  Icons.play_circle,
                                                  size: 60.w,
                                                  color: Colors
                                                      .blueAccent),
                                              if (chatProvider
                                                  .uploadStatus[index])
                                                const Positioned.fill(
                                                  child: Icon(
                                                    Icons.play_circle,
                                                    color: Colors.white,
                                                    size: 40.0,
                                                  ),
                                                ),
                                            ],
                                          ),
                                          SizedBox(height: 5.h),
                                          if (chatProvider
                                              .uploadStatus[index])
                                            const SizedBox
                                                .shrink() // Empty SizedBox when uploadStatus is true
                                          else
                                            AnimatedSwitcher(
                                              duration: const Duration(
                                                  milliseconds: 500),
                                              child: chatProvider
                                                  .retryMap[
                                              index] ==
                                                  true
                                                  ? TextButton(
                                                onPressed: () {
                                                  resend(
                                                      chatProvider,
                                                      index,
                                                      message,
                                                      "video",
                                                      "N/A");
                                                },
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .error, // Replace with the desired icon
                                                      color: Colors
                                                          .red,
                                                    ),
                                                    const SizedBox(
                                                        width:
                                                        4), // Adjust the spacing between icon and text
                                                    Text(
                                                      '${AppLocalizations.of(context)!.sendingFailed} \n ${AppLocalizations.of(context)!.retry}',
                                                      style:
                                                      const TextStyle(
                                                        color: Colors
                                                            .red,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                                  : const CircularProgressIndicator(),
                                            ),
                                        ],
                                      ),
                                    ),
                                  if (message.msgType == "file")
                                    GestureDetector(
                                      onTap: () async {
                                        downloadFile(
                                            message.message!, fileType);
                                      },
                                      child: Column(
                                        children: [
                                          if (fileType == "pdf")
                                            Column(
                                              children: [
                                                const Icon(
                                                  Icons.picture_as_pdf,
                                                  size: 50,
                                                  color: Colors
                                                      .red, // Set your preferred color
                                                ),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets
                                                      .all(8.0),
                                                  child: Text(
                                                    message.fileName,
                                                    softWrap: true,
                                                    style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                        FontWeight
                                                            .w500),
                                                  ),
                                                )
                                              ],
                                            ),
                                          if (fileType == "doc")
                                            Column(
                                              children: [
                                                const Icon(
                                                  Icons
                                                      .document_scanner_rounded,
                                                  size: 50,
                                                  color: Colors
                                                      .red, // Set your preferred color
                                                ),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets
                                                      .all(8.0),
                                                  child: Text(
                                                    message.fileName,
                                                    softWrap: true,
                                                    style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                        FontWeight
                                                            .w500),
                                                  ),
                                                )
                                              ],
                                            ),
                                          if (fileType == "docx")
                                            Column(
                                              children: [
                                                const Icon(
                                                  Icons
                                                      .document_scanner_outlined,
                                                  size: 50,
                                                  color: Colors
                                                      .red, // Set your preferred color
                                                ),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets
                                                      .all(8.0),
                                                  child: Text(
                                                    message.fileName,
                                                    softWrap: true,
                                                    style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                        FontWeight
                                                            .w500),
                                                  ),
                                                )
                                              ],
                                            ),
                                          if (fileType == "xls")
                                            Column(
                                              children: [
                                                const Icon(
                                                  Icons.document_scanner,
                                                  size: 50,
                                                  color: Colors
                                                      .red, // Set your preferred color
                                                ),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets
                                                      .all(8.0),
                                                  child: ConstrainedBox(
                                                    constraints:
                                                    BoxConstraints(
                                                      maxWidth: MediaQuery.of(
                                                          context)
                                                          .size
                                                          .width -
                                                          120.w,
                                                    ),
                                                    child: Text(
                                                      message.fileName,
                                                      style:
                                                      const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                        FontWeight
                                                            .w500,
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          if (fileType == "xlsx")
                                            Column(
                                              children: [
                                                const Icon(
                                                  Icons.document_scanner,
                                                  size: 50,
                                                  color: Colors
                                                      .red, // Set your preferred color
                                                ),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets
                                                      .all(8.0),
                                                  child: Text(
                                                    message.fileName,
                                                    softWrap: true,
                                                    style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                        FontWeight
                                                            .w500),
                                                  ),
                                                )
                                              ],
                                            ),
                                          if (fileType == "zip")
                                            Column(
                                              children: [
                                                const Icon(
                                                  Icons.folder_zip,
                                                  size: 50,
                                                  color: Colors
                                                      .red, // Set your preferred color
                                                ),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets
                                                      .all(8.0),
                                                  child: Text(
                                                    message.fileName,
                                                    softWrap: true,
                                                    style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                        FontWeight
                                                            .w500),
                                                  ),
                                                )
                                              ],
                                            ),
                                          if (fileType == "csv")
                                            Column(
                                              children: [
                                                const Icon(
                                                  Icons.file_copy_sharp,
                                                  size: 50,
                                                  color: Colors
                                                      .red, // Set your preferred color
                                                ),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets
                                                      .all(8.0),
                                                  child: Text(
                                                    message.fileName,
                                                    softWrap: true,
                                                    style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                        FontWeight
                                                            .w500),
                                                  ),
                                                )
                                              ],
                                            ),
                                          SizedBox(height: 5.h),
                                          if (fileType == "apk")
                                            Column(
                                              children: [
                                                const Icon(
                                                  Icons
                                                      .app_shortcut_sharp,
                                                  size: 50,
                                                  color: Colors
                                                      .red, // Set your preferred color
                                                ),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets
                                                      .all(8.0),
                                                  child: Text(
                                                    message.fileName,
                                                    softWrap: true,
                                                    style: const TextStyle(
                                                        fontSize: 14,
                                                        fontWeight:
                                                        FontWeight
                                                            .w500),
                                                  ),
                                                )
                                              ],
                                            ),
                                          SizedBox(height: 5.h),
                                          if (chatProvider
                                              .uploadStatus[index])
                                            const SizedBox
                                                .shrink() // Empty SizedBox when uploadStatus is true
                                          else
                                            AnimatedSwitcher(
                                              duration: const Duration(
                                                  milliseconds: 500),
                                              child: chatProvider
                                                  .retryMap[
                                              index] ==
                                                  true
                                                  ? TextButton(
                                                onPressed: () {
                                                  resend(
                                                      chatProvider,
                                                      index,
                                                      message,
                                                      "file",
                                                      fileType);
                                                },
                                                child: Row(
                                                  children: [
                                                    const Icon(
                                                      Icons
                                                          .error, // Replace with the desired icon
                                                      color: Colors
                                                          .red,
                                                    ),
                                                    const SizedBox(
                                                        width:
                                                        4), // Adjust the spacing between icon and text
                                                    Text(
                                                      '${AppLocalizations.of(context)!.sendingFailed} \n ${AppLocalizations.of(context)!.retry}',
                                                      style:
                                                      const TextStyle(
                                                        color: Colors
                                                            .red,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              )
                                                  : const CircularProgressIndicator(),
                                            ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                            if (isSentByUser)
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: Colors.blue[200],
                                ),
                                padding: EdgeInsets.all(1.w),
                                margin: REdgeInsets.only(bottom: 28),
                                child: Container(
                                  width: 18.w,
                                  height: 18.h,
                                  decoration: const BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.blue,
                                  ),
                                  child: CircleAvatar(
                                    backgroundImage: (UserData
                                        .photo.isNotEmpty)
                                        ? MemoryImage(Uint8List.fromList(
                                        base64
                                            .decode(UserData.photo)))
                                        : const AssetImage(
                                        'assets/images/profile.png')
                                    as ImageProvider<Object>,
                                    radius: 20.r,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                )
                    : Center(
                    child: Padding(
                      padding: REdgeInsets.symmetric(vertical: 40),
                      child:
                      Text(AppLocalizations.of(context)!.noConversation),
                    )),
                // Divider(height: 1.h),
                Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                  ),
                  child: _buildTextComposer(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextComposer() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 8.w),
      child: Row(
        children: [
          Flexible(
            child: Container(
              padding: EdgeInsets.only(
                left: 10.w,
                bottom: 10.h,
                top: 10.h,
              ),
              height: 60.h,
              width: double.infinity,
              color: Colors.white,
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      showCustomBottomSheet(context);
                    },
                    child: Container(
                      height: 30.h,
                      width: 30.w,
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(30.w),
                      ),
                      child: Icon(
                        Icons.add,
                        color: Theme.of(context).primaryColor,
                        size: 20.sp,
                      ),
                    ),
                  ),
                  SizedBox(width: 15.w),
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.writeMessage,
                        hintStyle: const TextStyle(color: Colors.black54),
                        border: InputBorder.none,
                      ),
                      controller: textController,
                    ),
                  ),
                  SizedBox(width: 15.w),
                  FloatingActionButton(
                    onPressed: () async {
                      if (textController.text.isEmpty) {
                        return;
                      } else {
                        final text = textController.text;
                        final List<String> textChunks = [];

                        textChunks.add(text);

                        if (context.read<ChatProvider>().customerServiceId ==
                            '') {
                          await context.read<ChatProvider>().chatRequest();
                        }
                        if (context.read<ChatProvider>().customerServiceId ==
                            'offline') {
                          return;
                        }

                        await context
                            .read<ChatProvider>()
                            .sendMessageText(textChunks, "text");

                        textController.text = "";
                        scrollToBottom();
                      }
                    },
                    backgroundColor: Theme.of(context).primaryColor,
                    elevation: 0,
                    child: Icon(
                      Icons.send,
                      color: Colors.white,
                      size: 18.sp,
                    ),
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void showCustomBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.0))),
      builder: (BuildContext context) {
        return FractionallySizedBox(
          heightFactor: 0.2.h,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildOption(context, AppLocalizations.of(context)!.selectImage,
                  Icons.image, "image"),
              _buildOption(context, AppLocalizations.of(context)!.selectVideo,
                  Icons.video_camera_back_outlined, "video"),
              _buildOption(context, AppLocalizations.of(context)!.selectFile,
                  Icons.file_present_outlined, "file"),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOption(
      BuildContext context, String text, IconData icon, String type) {
    return Expanded(
      child: InkWell(
        onTap: () async {
          if (type == "image") {
            await _selectImages();
          }
          if (type == "video") {
            await _selectVideo();
          }
          if (type == "file") {
            await _selectDocument();
          }
          //Navigator.of(context).pop();
        },
        child: Padding(
          padding: EdgeInsets.all(18.w),
          child: Column(
            children: [
              Icon(icon, size: 32.sp),
              SizedBox(height: 8.h),
              Text(text, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectImages() async {
    final imagePicker = ImagePicker();
    try {
      final pickedImage = await imagePicker.pickImage(
        maxHeight: 800,
        maxWidth: 800,
        imageQuality: 100,
        source: ImageSource.gallery,
      );

      if (pickedImage != null) {
        selectedImageFile = File(pickedImage.path);
        List<int> imageBytes = selectedImageFile!.readAsBytesSync();
        String base64String = base64Encode(imageBytes);
        const chunkSize = 60 * 1024;

        context.read<ChatProvider>().base64Chunks.clear();

        for (int i = 0; i < base64String.length; i += chunkSize) {
          int end = i + chunkSize < base64String.length
              ? i + chunkSize
              : base64String.length;
          String chunk = base64String.substring(i, end);

          context.read<ChatProvider>().base64Chunks.add(chunk);
        }

        if (context.read<ChatProvider>().customerServiceId == '') {
          await context.read<ChatProvider>().chatRequest();
        }
        if (context.read<ChatProvider>().customerServiceId == 'offline') {
          return;
        }

        final dateTime = DateTime.now();
        final formattedTime = DateFormat('hh:mm a').format(dateTime);

        ChatModel data = ChatModel(
          sentBy: int.parse(UserData.userId),
          sentTo: int.parse(context.read<ChatProvider>().customerServiceId),
          sentId: context.read<ChatProvider>().uploadStatus.length - 1,
          message: base64String,
          msgType: "image",
          timestamp: formattedTime.toString(),
          serverTimestamp: formattedTime.toString(),
        );

        // Add the message to your chat history.
        context.read<ChatProvider>().addMessageFromServer(data);

        await context.read<ChatProvider>().sendMessageString(
            context.read<ChatProvider>().base64Chunks[0],
            "image",
            0,
            context.read<ChatProvider>().base64Chunks.length,
            0,
            'N/A');

        Navigator.of(context).pop();
      }
    } catch (e) {
      Toaster.error(AppLocalizations.of(context)!.failedToPick);
    }
  }

  Future<void> _selectVideo() async {
    final imagePicker = ImagePicker();
    try {
      final pickVideo = await imagePicker.pickVideo(
        source: ImageSource.gallery,
      );

      if (pickVideo != null) {
        File selectedVideoFile = File(pickVideo.path);

        // Save the video file to a temporary directory
        final appDir = await getApplicationDocumentsDirectory();
        final videoPath = '${appDir.path}/temp_video.mp4';
        await selectedVideoFile.copy(videoPath);

        // Send the video message
        String base64String = base64Encode(File(videoPath).readAsBytesSync());
        const chunkSize = 60 * 1024; // 60KB
        context.read<ChatProvider>().base64Chunks.clear();

        for (int i = 0; i < base64String.length; i += chunkSize) {
          int end = i + chunkSize < base64String.length
              ? i + chunkSize
              : base64String.length;
          String chunk = base64String.substring(i, end);

          context.read<ChatProvider>().base64Chunks.add(chunk);
        }

        if (context.read<ChatProvider>().customerServiceId == '') {
          await context.read<ChatProvider>().chatRequest();
        }

        if (context.read<ChatProvider>().customerServiceId == 'offline') {
          return;
        }

        final dateTime = DateTime.now();
        final formattedTime = DateFormat('hh:mm a').format(dateTime);

        ChatModel data = ChatModel(
          messageId: 0,
          chatId: 0,
          sentBy: int.parse(UserData.userId),
          sentTo: int.parse(context.read<ChatProvider>().customerServiceId),
          sentId: context.read<ChatProvider>().uploadStatus.length - 1,
          message: base64String,
          msgType: "video",
          timestamp: formattedTime.toString(),
          serverTimestamp: formattedTime.toString(),
        );

        context.read<ChatProvider>().addMessageFromServer(data);

        await context.read<ChatProvider>().sendMessageString(
            context.read<ChatProvider>().base64Chunks[0],
            "video",
            0,
            context.read<ChatProvider>().base64Chunks.length,
            0,
            'N/A');

        // Generate a video thumbnail after sending the video
        await _generateVideoThumbnail(
            context.read<ChatProvider>().chatList.length - 1, videoPath);

        Navigator.of(context).pop();
      }
    } catch (e) {
      Toaster.error('${AppLocalizations.of(context)!.failedToPick}: $e');
    }
  }

  Future<void> _selectDocument() async {
    final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: [
          'pdf',
          'xls',
          'xlsx',
          'doc',
          'docx',
          'zip',
          'csv',
          'apk'
        ]);

    if (result != null) {
      try {
        final selectedDocument =
            result.files.first; // Get the first selected document
        final filename = selectedDocument.name; // Get the filename

        //print(filename);
        final selectedDocumentFile = File(result.files.first.path!);
        final documentBytes = selectedDocumentFile.readAsBytesSync();
        final base64String = base64Encode(documentBytes);

        const chunkSize = 60 * 1024; // 60KB

        context.read<ChatProvider>().base64Chunks.clear();

        if (context.read<ChatProvider>().customerServiceId == '') {
          await context.read<ChatProvider>().chatRequest();
        }

        if (context.read<ChatProvider>().customerServiceId == 'offline') {
          return;
        }

        for (int i = 0; i < base64String.length; i += chunkSize) {
          int end = i + chunkSize < base64String.length
              ? i + chunkSize
              : base64String.length;
          String chunk = base64String.substring(i, end);

          context.read<ChatProvider>().base64Chunks.add(chunk);
        }

        final dateTime = DateTime.now();
        final formattedTime = DateFormat('hh:mm a').format(dateTime);

        ChatModel data = ChatModel(
            messageId: 0,
            chatId: 0,
            sentBy: int.parse(UserData.userId),
            sentTo: int.parse(context.read<ChatProvider>().customerServiceId),
            sentId: context.read<ChatProvider>().uploadStatus.length - 1,
            message: base64String,
            msgType: "file",
            timestamp: formattedTime.toString(),
            serverTimestamp: formattedTime.toString(),
            fileName: filename);

        context.read<ChatProvider>().addMessageFromServer(data);

        await context.read<ChatProvider>().sendMessageString(
            context.read<ChatProvider>().base64Chunks[0],
            "file",
            0,
            context.read<ChatProvider>().base64Chunks.length,
            0,
            filename);

        Navigator.of(context).pop();
      } catch (e) {
        Toaster.error(AppLocalizations.of(context)!.failedToPick);
      }
    }
  }

  void _showImageDialog(String base64Image) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          child: SizedBox(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height / 2,
            child: InteractiveViewer(
              child: Image.memory(
                convertBase64ToUint8List(base64Image)!,
                fit: BoxFit.contain,
              ),
            ),
          ),
        );
      },
    );
  }

  Uint8List? convertBase64ToUint8List(String base64String) {
    try {
      List<int> decodedBytes = base64Decode(base64String);
      return Uint8List.fromList(decodedBytes);
    } catch (e) {
      //print('Failed to decode: $e');
      return null;
    }
  }

  String detectFileType(String name) {
    List<String> parts = name.split('.');

    if (parts.length > 1) {
      String fileType = parts.last;

      parts.clear();
      return fileType.toLowerCase();
    } else {
      return '';
    }
  }

  /*void downloadFile(String base64String, String fileType) async {
    try {
      // Decode the base64 string
      List<int> bytes = base64.decode(base64String);

      final directory = await getApplicationDocumentsDirectory();
      String filePath = '${directory.path}/file.$fileType';

      Toaster.success(AppLocalizations.of(context)!.downloadingFile);
      File file = File(filePath);
      await file.writeAsBytes(bytes);
      Toaster.success(AppLocalizations.of(context)!.downloadSuccessful);
    } catch (e) {
      Toaster.error('${AppLocalizations.of(context)!.failedToPick}: $e');
    }
  }*/

  void downloadFile(String base64String, String fileType) async {
    try {
      // Decode the base64 string
      List<int> bytes = base64.decode(base64String);

      final directory = await getExternalStorageDirectory();
      String filePath = '${directory!.path}/file.$fileType';

      Toaster.success(AppLocalizations.of(context)!.downloadingFile);
      File file = File(filePath);
      await file.writeAsBytes(bytes);
      Toaster.success(AppLocalizations.of(context)!.downloadSuccessful);
    } catch (e) {
      Toaster.error('${AppLocalizations.of(context)!.failedToPick}: $e');
    }
  }

  void resend(ChatProvider chatProvider, int index, ChatModel message,
      String type, String fileType) async {
    if (chatProvider.disableResend) {
      return;
    }
    chatProvider.disableResend = true;
    chatProvider.retryMap[index] = false;
    chatProvider.uploadStatus.removeAt(index);
    chatProvider.reduceOneAfterIndex(message.sentId as int);
    chatProvider.message_sentId.remove((message.sentId!) as int);
    chatProvider.retryMap.remove(index);
    chatProvider.retryMap = chatProvider.updateKeys(chatProvider.retryMap);

    await chatProvider.chatRequest();
    final List<String> textChunks = [];
    textChunks.add(message.message!);
    if (chatProvider.customerServiceId == 'offline') {
      return;
    }
    chatProvider.chatList.remove(message);
    //setState(() {});
    const chunkSize = 60 * 1024;

    chatProvider.base64Chunks.clear();

    for (int i = 0; i < message.message!.length; i += chunkSize) {
      int end = i + chunkSize < message.message!.length
          ? i + chunkSize
          : message.message!.length;
      String chunk = message.message!.substring(i, end);

      chatProvider.base64Chunks.add(chunk);
    }

    final dateTime = DateTime.now();
    final formattedTime = DateFormat('hh:mm a').format(dateTime);

    ChatModel data = ChatModel(
      sentBy: int.parse(UserData.userId),
      sentTo: int.parse(chatProvider.customerServiceId),
      sentId: context.read<ChatProvider>().uploadStatus.length,
      message: message.message!,
      msgType: type,
      timestamp: formattedTime.toString(),
      serverTimestamp: formattedTime.toString(),
      fileName: fileType,
    );

    // Add the message to your chat history.
    chatProvider.addMessageFromServer(data);

    await chatProvider.sendMessageString(chatProvider.base64Chunks[0], type, 0,
        chatProvider.base64Chunks.length, 0, 'N/A');
  }
}