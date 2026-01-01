import 'package:com.grozziie.printer/features/auto_chatboot/auto_chat_screen.dart';
import 'package:com.grozziie.printer/utility/constants/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'global_state.dart';

class GlobalChatHead {
  static OverlayEntry? _entry;
  static bool isShowing = false;

  static Offset position = const Offset(280, 500);

  static void show(BuildContext context) {
    if (isShowing) return;

    isShowing = true;
    _entry = OverlayEntry(
      builder: (_) => _ChatHeadDraggable(),
    );

    Overlay.of(context, rootOverlay: true).insert(_entry!);
  }

  static void hide() {
    if (!isShowing) return;

    _entry?.remove();
    _entry = null;
    isShowing = false;
  }

  static void refresh() {
    _entry?.markNeedsBuild();
  }
}

class _ChatHeadDraggable extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.of(context).size;

    return Positioned(
      left: GlobalChatHead.position.dx,
      top: GlobalChatHead.position.dy,
      child: GestureDetector(
        onPanUpdate: (details) {

          GlobalChatHead.position += details.delta;

          final maxX = screen.width - 60;
          final maxY = screen.height - kBottomNavigationBarHeight - 60;

          GlobalChatHead.position = Offset(
            GlobalChatHead.position.dx.clamp(0, maxX),
            GlobalChatHead.position.dy.clamp(0, maxY),
          );

          // Rebuild Overlay
          GlobalChatHead.refresh();
        },
        child: _ChatHeadBubble(),
      ),
    );
  }
}

class _ChatHeadBubble extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        GlobalChatHead.hide();
        final module = currentModule.value;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(moduleType: module),
          ),
        ).then((_) {
          if (!GlobalChatHead.isShowing) GlobalChatHead.show(context);
        });
      },
      child: Container(
        width: 65.w,
        height: 65.h,
        decoration: BoxDecoration(
          color: DColors.primary, // 🔥 your primary background
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              spreadRadius: 2,
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: EdgeInsets.all(12.w),
        child: ValueListenableBuilder<ModuleType>(
          valueListenable: currentModule,
          builder: (_, module, __) {
            return Image.asset(
              imageForModule(module),
              fit: BoxFit.contain,
            );
          },
        ),
      ),
    );
  }
}

String imageForModule(ModuleType module) {
  switch (module) {
    case ModuleType.dot:
      return "assets/home/dotChat.png";
    case ModuleType.thermal:
      return "assets/home/thermalChat.png";
    case ModuleType.attendance:
      return "assets/home/attendanceChat.png";
    case ModuleType.onlinePrinter:
      return "assets/home/onlineChat.png";
    case ModuleType.powerBank:
      return "assets/home/powerBankChat.png";
    case ModuleType.faceAttendance:
      return "assets/home/faceChat.png";
    default:
      return "assets/icons/messenger_icon.png";
  }
}
