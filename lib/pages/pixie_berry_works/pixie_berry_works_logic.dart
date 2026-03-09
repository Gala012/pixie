import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import '../../db_pixie_berry/db_pixie_berry_service.dart';
import '../../utils/index.dart';
class PBWorksLogic extends GetxController {
  final _db = Get.find<DbPixieBerryService>();
  final selectedTab = 0.obs;
  final isLoading = false.obs;
  final unlockedCount = 0.obs;
  final totalCount = 63.obs;
  final completionRate = 0.0.obs;
  final inProgressWorks = <WorkItem>[].obs;
  final completedWorks = <WorkItem>[].obs;
  final favoriteWorks = <WorkItem>[].obs;
  final showDialog = false.obs;
  WorkItem? selectedWork;
  final artworkKey = GlobalKey();
  @override
  void onInit() {
    super.onInit();
    _loadTotalCount();
    _loadData();
  }
  void onTabChange(int i) => selectedTab.value = i;
  List<WorkItem> get currentList {
    switch (selectedTab.value) {
      case 0:
        return inProgressWorks;
      case 1:
        return completedWorks;
      case 2:
        return favoriteWorks;
      default:
        return inProgressWorks;
    }
  }
  Future<void> _loadTotalCount() async {
    try {
      final jsonStr =
          await rootBundle.loadString('assets/pixie_data/index.json');
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      totalCount.value = data['totalImages'] as int? ?? 63;
    } catch (e) {
      print('Error loading total count: $e');
    }
  }
  Future<void> _loadData() async {
    isLoading.value = true;
    try {
      final progressList = await _db.getAllColoringProgress();
      final List<WorkItem> allWorks = [];
      for (final progress in progressList) {
        final imageData = await _loadImageData(progress.imageId, progress);
        if (imageData != null) {
          allWorks.add(WorkItem(
            id: progress.imageId,
            name: imageData['name'],
            pattern: imageData['pattern'],
            progress: progress.completionRate,
            isFav: progress.isFavorite == 1,
            pixelGrid: imageData['pixelGrid'],
            colors: imageData['colors'],
            paintedGrid: imageData['paintedGrid'],
            customColors: imageData['customColors'],
          ));
        }
      }
      inProgressWorks.value = allWorks.where((w) => w.progress < 1.0).toList()
        ..sort((a, b) => b.progress.compareTo(a.progress));
      completedWorks.value = allWorks.where((w) => w.progress >= 1.0).toList();
      favoriteWorks.value = allWorks.where((w) => w.isFav).toList();
      unlockedCount.value = progressList.length;
      if (progressList.isNotEmpty) {
        final totalRate =
            progressList.fold<double>(0, (sum, p) => sum + p.completionRate);
        completionRate.value = (totalRate / progressList.length) * 100;
      } else {
        completionRate.value = 0.0;
      }
    } catch (e) {
      errorToast('Failed to load works');
    } finally {
      isLoading.value = false;
    }
  }
  Future<Map<String, dynamic>?> _loadImageData(
      String imageId, dynamic progress) async {
    try {
      final jsonStr = await rootBundle
          .loadString('assets/pixie_data/images/$imageId/mapping.json');
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      final name = data['name'] as String;
      final gridWidth = data['width'] as int;
      final gridHeight = data['height'] as int;
      final pixelsList = data['pixels'] as List;
      final pixelGrid = pixelsList
          .map((row) => (row as List).map((v) => (v as num).toInt()).toList())
          .toList();
      final colors = <int, Color>{};
      final colorsMap = data['colors'] as Map<String, dynamic>;
      for (final entry in colorsMap.entries) {
        colors[int.parse(entry.key)] = _hexToColor(entry.value as String);
      }
      final paintedGrid = _parsePaintedGrid(
        progress.colorData,
        gridHeight,
        gridWidth,
      );
      final customColors = <int, Color>{};
      if (progress.customColors != null) {
        try {
          final customMap =
              jsonDecode(progress.customColors!) as Map<String, dynamic>;
          for (final entry in customMap.entries) {
            customColors[int.parse(entry.key)] =
                _hexToColor(entry.value as String);
          }
        } catch (_) {}
      }
      final pattern = name.hashCode.abs() % 4;
      return {
        'name': name,
        'pattern': pattern,
        'pixelGrid': pixelGrid,
        'colors': colors,
        'paintedGrid': paintedGrid,
        'customColors': customColors,
        'width': gridWidth,
        'height': gridHeight,
      };
    } catch (e) {
      return null;
    }
  }
  Color _hexToColor(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
  List<List<bool>> _parsePaintedGrid(String? colorData, int height, int width) {
    if (colorData == null) {
      return List.generate(height, (_) => List.filled(width, false));
    }
    try {
      final data = jsonDecode(colorData) as List;
      final paintedGrid = <List<bool>>[];
      for (int r = 0; r < data.length && r < height; r++) {
        final row = data[r] as List;
        final boolRow = <bool>[];
        for (int c = 0; c < row.length && c < width; c++) {
          boolRow.add((row[c] as num).toInt() == 1);
        }
        paintedGrid.add(boolRow);
      }
      return paintedGrid;
    } catch (_) {
      return List.generate(height, (_) => List.filled(width, false));
    }
  }
  void onLongPressWork(WorkItem work) {
    selectedWork = work;
    showDialog.value = true;
  }
  void onCloseDialog() {
    showDialog.value = false;
    selectedWork = null;
  }
  void onColorTap() {
    if (selectedWork == null) return;
    onCloseDialog();
    Get.toNamed('/pixie_berry_coloring', arguments: {'id': selectedWork!.id});
  }
  Future<void> onShareTap() async {
    if (selectedWork == null) return;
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
        onCloseDialog();
      } else {
        errorToast('Failed to save');
      }
    } catch (e) {
      errorToast('Save failed');
    }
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
        if (renderObject == null || renderObject is! RenderRepaintBoundary) {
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
      print('Capture error: $e');
      return null;
    }
  }
  void onResetTap() {
    if (selectedWork == null) return;
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.warning_rounded,
                  color: Color(0xFFFA5053), size: 48),
              const SizedBox(height: 16),
              const Text('Reset Progress?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text(
                'This will erase all coloring progress for this image. This action cannot be undone.',
                style: TextStyle(fontSize: 14, color: Color(0xFF888888)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: const Color(0xFFF5F5F5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel',
                          style: TextStyle(
                              color: Color(0xFF555555),
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Get.back();
                        _confirmReset();
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: const Color(0xFFFA5053),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Reset',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  Future<void> _confirmReset() async {
    if (selectedWork == null) return;
    try {
      final result = await _db.resetColoringProgress(selectedWork!.id);
      if (result > 0) {
        successToast('Progress reset');
        onCloseDialog();
        await _loadData();
      } else {
        errorToast('Failed to reset');
      }
    } catch (e) {
      print('Reset error: $e');
      errorToast('Reset failed');
    }
  }
  void onDeleteTap() {
    if (selectedWork == null) return;
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.delete_outline_rounded,
                  color: Color(0xFFFA5053), size: 48),
              const SizedBox(height: 16),
              const Text('Delete Work?',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              const Text(
                'This will remove this work from your list. This action cannot be undone.',
                style: TextStyle(fontSize: 14, color: Color(0xFF888888)),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: const Color(0xFFF5F5F5),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Cancel',
                          style: TextStyle(
                              color: Color(0xFF555555),
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextButton(
                      onPressed: () {
                        Get.back();
                        _confirmDelete();
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: const Color(0xFFFA5053),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Delete',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  Future<void> _confirmDelete() async {
    if (selectedWork == null) return;
    try {
      final result = await _db.deleteColoringProgress(selectedWork!.id);
      if (result > 0) {
        successToast('Work deleted');
        onCloseDialog();
        await _loadData();
      } else {
        errorToast('Failed to delete');
      }
    } catch (e) {
      print('Delete error: $e');
      errorToast('Delete failed');
    }
  }
  Future<void> refreshData() async {
    await _loadData();
  }
}
class WorkItem {
  final String id;
  final String name;
  final int pattern;
  final double progress;
  final bool isFav;
  final List<List<int>> pixelGrid;
  final Map<int, Color> colors;
  final List<List<bool>> paintedGrid;
  final Map<int, Color> customColors;
  const WorkItem({
    required this.id,
    required this.name,
    required this.pattern,
    required this.progress,
    required this.isFav,
    required this.pixelGrid,
    required this.colors,
    required this.paintedGrid,
    required this.customColors,
  });
}
