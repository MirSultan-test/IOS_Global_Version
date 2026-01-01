import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FilePreview extends StatefulWidget {
  final String url;
  final double size;
  final Offset? focusPoint; // Optional: coordinates to focus on (0.0 to 1.0)

  const FilePreview({
    Key? key,
    required this.url,
    this.size = 250,
    this.focusPoint,
  }) : super(key: key);

  @override
  State<FilePreview> createState() => _FilePreviewState();
}

class _FilePreviewState extends State<FilePreview> {
  final TransformationController _transformationController = TransformationController();

  @override
  void initState() {
    super.initState();
    if (widget.focusPoint != null) {
      // Navigate to specific location after the widget is built
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _navigateToPoint(widget.focusPoint!);
      });
    }
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  bool _isImage(String url) {
    final lower = url.toLowerCase();
    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.endsWith('.gif') ||
        lower.endsWith('.webp');
  }

  void _navigateToPoint(Offset point, {double zoom = 2.0}) {
    // Convert normalized coordinates (0.0 to 1.0) to actual position
    final double x = -point.dx * widget.size.w * zoom + (widget.size.w / 2);
    final double y = -point.dy * widget.size.w * zoom + (widget.size.w / 2);

    final Matrix4 matrix = Matrix4.identity()
      ..translate(x, y)
      ..scale(zoom);

    _transformationController.value = matrix;
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  void _showFullscreenImage(BuildContext context) {
    showDialog(
      context: context,
      barrierColor: Colors.black87,
      builder: (context) => _FullscreenImageDialog(url: widget.url),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        GestureDetector(
          onTap: _isImage(widget.url) ? () => _showFullscreenImage(context) : null,
          child: Container(
            width: widget.size.w,
            height: widget.size.w,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: _isImage(widget.url)
                  ? Stack(
                children: [
                  Image.network(
                    widget.url,
                    width: widget.size.w,
                    height: widget.size.w,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) =>
                        Icon(Icons.broken_image, size: widget.size / 2),
                  ),
                  // Zoom icon overlay
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Icon(
                        Icons.zoom_in,
                        color: Colors.white,
                        size: 20.w,
                      ),
                    ),
                  ),
                ],
              )
                  : Icon(Icons.insert_drive_file,
                  size: widget.size / 2, color: Colors.grey),
            ),
          ),
        ),
      ],
    );
  }
}

// Fullscreen image dialog with zoom capabilities
class _FullscreenImageDialog extends StatefulWidget {
  final String url;

  const _FullscreenImageDialog({required this.url});

  @override
  State<_FullscreenImageDialog> createState() => _FullscreenImageDialogState();
}

class _FullscreenImageDialogState extends State<_FullscreenImageDialog> {
  final TransformationController _transformationController = TransformationController();

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transformationController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: EdgeInsets.all(20),
      child: Stack(
        children: [
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width - 40,
              height: MediaQuery.of(context).size.width - 40,
              // decoration: BoxDecoration(
              //   border: Border.all(color: Colors.grey),
              //   borderRadius: BorderRadius.circular(8),
              // ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: InteractiveViewer(
                  transformationController: _transformationController,
                  minScale: 1.0,
                  maxScale: 5.0,
                  boundaryMargin: EdgeInsets.all(double.infinity),
                  child: Image.network(
                    widget.url,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) =>
                        Icon(Icons.broken_image, size: 100.w),
                  ),
                ),
              ),
            ),
          ),
          // Reset zoom button
          // Positioned(
          //   top: 20,
          //   left: 20,
          //   child: Material(
          //     color: Colors.black54,
          //     borderRadius: BorderRadius.circular(20),
          //     child: InkWell(
          //       onTap: _resetZoom,
          //       borderRadius: BorderRadius.circular(20),
          //       child: Padding(
          //         padding: EdgeInsets.all(8.w),
          //         child: Icon(
          //           Icons.reset_tv,
          //           color: Colors.white,
          //           size: 24.w,
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
          // Close button
          Positioned(
            top: 20,
            right: 20,
            child: Material(
              color: Colors.black54,
              borderRadius: BorderRadius.circular(20),
              child: InkWell(
                onTap: () => Navigator.pop(context),
                borderRadius: BorderRadius.circular(20),
                child: Padding(
                  padding: EdgeInsets.all(8.w),
                  child: Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 24.w,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}