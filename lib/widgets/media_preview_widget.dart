import 'dart:io';
import 'package:flutter/material.dart';

class MediaPreviewWidget extends StatelessWidget {
  final List<String> mediaPaths;
  final Function(int) onRemove;

  const MediaPreviewWidget({
    Key? key,
    required this.mediaPaths,
    required this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (mediaPaths.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 120,
      margin: const EdgeInsets.only(top: 10),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: mediaPaths.length,
        itemBuilder: (context, index) {
          final isVideo = mediaPaths[index].endsWith('.mp4');
          return AnimatedOpacity(
            opacity: 1.0, 
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            child: Container(
              margin: const EdgeInsets.only(right: 10),
              width: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
                image: !isVideo ? DecorationImage(
                  image: FileImage(File(mediaPaths[index])),
                  fit: BoxFit.cover,
                ) : null,
                color: isVideo ? Colors.black : null,
              ),
              child: Stack(
                children: [
                  if (isVideo)
                    const Center(
                      child: Icon(Icons.play_circle_fill, color: Colors.white, size: 30),
                    ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => onRemove(index),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.close, color: Colors.white, size: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
