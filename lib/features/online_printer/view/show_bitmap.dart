import 'dart:typed_data';
import 'package:flutter/material.dart';

class ShowBitmapsPage extends StatelessWidget {
  final List<Uint8List> images;

  const ShowBitmapsPage({super.key, required this.images});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Preview Bitmaps"),
      ),
      body: images.isEmpty
          ? const Center(child: Text("No images to display"))
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: images.length,
        itemBuilder: (context, index) {
          return Column(
            children: [
              Text("Image ${index + 1}", style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Image.memory(images[index]),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}
