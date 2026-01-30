import 'package:flutter/material.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:photo_view/photo_view.dart';


class NotificationDialogHelper {
  static void showNotificationDialog(
      BuildContext context, {
        required String title,
        required String body,
        String? imageUrl,
      }) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            title.isEmpty ? tr("note_content_dialog") : title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: Container(
            constraints: BoxConstraints(
              maxHeight: screenHeight * 0.7,
              maxWidth: screenWidth * 0.9,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===== نص المحتوى =====
                  SelectableText(
                    body,
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 16),

                  // ===== الصورة (إن وجدت) =====
                  if (imageUrl != null && imageUrl.isNotEmpty)
                    SizedBox(
                      height: screenHeight * 0.4,
                      width: screenWidth * 0.9,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: PhotoView(
                          imageProvider: NetworkImage(imageUrl),
                          backgroundDecoration: const BoxDecoration(
                            color: Colors.transparent,
                          ),
                          minScale: PhotoViewComputedScale.contained,
                          maxScale: PhotoViewComputedScale.covered * 3,
                        ),
                      ),
                    )
                  else
                    const SizedBox.shrink(),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(tr("close")),
            ),
          ],
        );
      },
    );
  }
}
