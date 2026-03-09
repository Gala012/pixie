import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../utils/index.dart';
class PBResultLogic extends GetxController {
  late String imageId;
  late String imageName;
  late List<List<int>> pixelGrid;
  late List<List<bool>> paintedGrid;
  late Map<int, Color> colors;
  final artworkKey = GlobalKey();
  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    imageId = args['imageId'] as String? ?? '';
    imageName = args['imageName'] as String? ?? 'Artwork';
    pixelGrid = args['pixelGrid'] as List<List<int>>? ?? [];
    paintedGrid = args['paintedGrid'] as List<List<bool>>? ?? [];
    colors = args['colors'] as Map<int, Color>? ?? {};
  }
  Future<void> onShareTap() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      final imageBytes = await _captureArtwork();
      if (imageBytes == null || imageBytes.isEmpty) {
        errorToast('Failed to capture artwork');
        return;
      }
      final appDir = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'artwork_$timestamp.png';
      final filePath = '${appDir.path}/$fileName';
      final file = File(filePath);
      await file.writeAsBytes(imageBytes, flush: true);
      if (!await file.exists()) {
        errorToast('File not created');
        return;
      }
      final fileSize = await file.length();
      if (fileSize == 0) {
        errorToast('File is empty');
        return;
      }
      final box = Get.context?.findRenderObject() as RenderBox?;
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(filePath)],
          subject: imageName,
          text: 'Check out my artwork!',
          sharePositionOrigin: box != null
              ? box.localToGlobal(Offset.zero) & box.size
              : null,
        )

      );
      Future.delayed(const Duration(seconds: 5), () {
        if (file.existsSync()) {
          file.deleteSync();
        }
      });
    } catch (e) {
      errorToast('Share failed: ${e.toString()}');
    }
  }
  Future<void> onSaveTap() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      final imageBytes = await _captureArtwork();
      if (imageBytes == null) {
        errorToast('Failed to capture artwork');
        return;
      }
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final result = await ImageGallerySaverPlus.saveImage(
        imageBytes,
        name: 'pixie_berry_$timestamp',
        quality: 100,
        isReturnImagePathOfIOS: true,
      );
      if (result != null && result['isSuccess'] == true) {
        successToast('Saved to gallery!');
      } else {
        errorToast('Failed to save');
      }
    } catch (e) {
      errorToast('Save failed: ${e.toString()}');
    }
  }
  void onBackHome() {
    Get.back();
    Get.back();
  }
  Future<Uint8List?> _captureArtwork() async {
    try {
      for (int i = 0; i < 3; i++) {
        await Future.delayed(const Duration(milliseconds: 100));
        final context = artworkKey.currentContext;
        if (context == null) {
          if (i == 2) return null;
          continue;
        }
        final RenderObject? renderObject = context.findRenderObject();
        if (renderObject == null) {
          if (i == 2) return null;
          continue;
        }
        if (renderObject is! RenderRepaintBoundary) {
          if (i == 2) return null;
          continue;
        }
        try {
          final ui.Image image = await renderObject.toImage(pixelRatio: 3.0);
          final ByteData? byteData =
              await image.toByteData(format: ui.ImageByteFormat.png);
          final bytes = byteData?.buffer.asUint8List();
          image.dispose();
          if (bytes != null && bytes.isNotEmpty) {
            return bytes;
          }
        } catch (e) {
          if (i == 2) return null;
          continue;
        }
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
