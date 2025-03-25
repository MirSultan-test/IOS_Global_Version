
import 'package:com.grozziie.printer/created_label_widgets/variable.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImagesTakeContainer extends StatefulWidget {
  final Widget imageDate;
  final int imageIndex;

  const ImagesTakeContainer({
    super.key,
    required this.imageIndex,
    required this.imageDate,
  });

  @override
  ImagesTakeContainerState createState() => ImagesTakeContainerState();
}

class ImagesTakeContainerState extends State<ImagesTakeContainer> {
  double imageContainerHeight = 100.0;
  double minImageContainerHeight = 50.0;

  @override
  void initState() {
    super.initState();
    imagePicker = ImagePicker();
  }


  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          margin: const EdgeInsets.all(5),
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
          width: updateImageSize[widget.imageIndex],
          height: updateImageSize[widget.imageIndex],
          decoration: BoxDecoration(
            border: imageBorderWidget
                ? Border.all(
                    color: selectedImageCodeIndex == widget.imageIndex
                        ? Colors.blue
                        : Colors.transparent,
                    width: 2.0)
                : null,
          ),
          child: widget.imageDate
        ),
        Positioned(
          right: 0,
          bottom: 0,
          child: GestureDetector(
            onPanUpdate: (details) {
              _handleResizeGesture(details, widget.imageIndex);
            },
            child: Visibility(
              visible: selectedImageCodeIndex == widget.imageIndex
                  ? imageBorderWidget
                  : false,
              child: SizedBox(
                width: 20,
                height: 20,
                child: Image.asset('assets/icons/zoom_icon.png'),
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _handleResizeGesture(DragUpdateDetails details, int? imageIndex) {
    if (selectedImageCodeIndex == imageIndex) {
      setState(() {
        final newImageSize =
            updateImageSize[selectedImageCodeIndex] + details.delta.dx;

        updateImageSize[selectedImageCodeIndex] =
            newImageSize >= minImageContainerHeight
                ? newImageSize
                : minImageContainerHeight;
      });
    }
  }

}
