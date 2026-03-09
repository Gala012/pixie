import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../db_pixie_berry/db_pixie_berry_service.dart';
import '../../utils/index.dart';
class ImageItem {
  final String id;
  final String name;
  final String category;
  final bool isBlind;
  double completionRate;
  int status;
  List<List<int>> pixelGrid;
  List<List<bool>> paintedGrid;
  Map<int, Color> colors;
  ImageItem({
    required this.id,
    required this.name,
    required this.category,
    this.isBlind = false,
    this.completionRate = 0.0,
    this.status = 0,
    this.pixelGrid = const [],
    this.paintedGrid = const [],
    this.colors = const {},
  });
}
class PBHomeLogic extends GetxController {
  final selectedMain = 0.obs;
  final mainTabs = [
    'All',
    'Blind Box',
    'Anime',
    'Love',
    'Simple',
    'Birthday',
    'Food',
    'Animal',
    'Christmas'
  ];
  final _allItems = <ImageItem>[].obs;
  final isLoading = true.obs;
  static const _blindBoxCategory = 'custom';
  DbPixieBerryService get _db => Get.find<DbPixieBerryService>();
  @override
  void onInit() {
    super.onInit();
    _loadData();
  }
  Future<void> _loadData() async {
    isLoading.value = true;
    try {
      final jsonStr =
          await rootBundle.loadString('assets/pixie_data/index.json');
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      final List imageList = data['images'] as List;
      final progressList = await _db.getAllColoringProgress();
      final progressMap = {for (final p in progressList) p.imageId: p};
      final items = <ImageItem>[];
      for (final img in imageList) {
        final id = img['id'] as String;
        final category = img['category'] as String;
        final progress = progressMap[id];
        final isBlind = category == _blindBoxCategory;
        final coloringData = await _loadImageData(id);
        List<List<bool>> paintedGrid = [];
        if (progress?.colorData != null) {
          paintedGrid = _parsePaintedGrid(
            progress!.colorData!,
            coloringData['height'],
            coloringData['width'],
          );
        }
        items.add(ImageItem(
          id: id,
          name: img['name'] as String,
          category: category,
          isBlind: isBlind,
          completionRate: progress?.completionRate ?? 0.0,
          status: progress == null
              ? 0
              : (progress.isCompleted == 1
                  ? 2
                  : (progress.completionRate > 0 ? 1 : 0)),
          pixelGrid: coloringData['pixelGrid'],
          paintedGrid: paintedGrid,
          colors: coloringData['colors'],
        ));
      }
      _allItems.value = items;
    } catch (e) {
      print('Failed to load images: $e');
      errorToast('Failed to load images');
    } finally {
      isLoading.value = false;
    }
  }
  Future<Map<String, dynamic>> _loadImageData(String imageId) async {
    try {
      final jsonStr = await rootBundle
          .loadString('assets/pixie_data/images/$imageId/mapping.json');
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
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
      return {
        'pixelGrid': pixelGrid,
        'colors': colors,
        'width': gridWidth,
        'height': gridHeight,
      };
    } catch (e) {
      return {
        'pixelGrid': <List<int>>[],
        'colors': <int, Color>{},
        'width': 0,
        'height': 0,
      };
    }
  }
  List<List<bool>> _parsePaintedGrid(String colorData, int height, int width) {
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
      return [];
    }
  }
  Color _hexToColor(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
  Future<void> refreshProgress() async {
    try {
      final progressList = await _db.getAllColoringProgress();
      final progressMap = {for (final p in progressList) p.imageId: p};
      for (final item in _allItems) {
        final progress = progressMap[item.id];
        item.completionRate = progress?.completionRate ?? 0.0;
        item.status = progress == null
            ? 0
            : (progress.isCompleted == 1
                ? 2
                : (progress.completionRate > 0 ? 1 : 0));
        if (progress?.colorData != null && item.pixelGrid.isNotEmpty) {
          item.paintedGrid = _parsePaintedGrid(
            progress!.colorData!,
            item.pixelGrid.length,
            item.pixelGrid.isNotEmpty ? item.pixelGrid[0].length : 0,
          );
        }
      }
      _allItems.refresh();
    } catch (_) {}
  }
  void onMainTab(int i) {
    selectedMain.value = i;
  }
  List<ImageItem> get displayItems {
    switch (selectedMain.value) {
      case 0:
        return _allItems.where((e) => !e.isBlind).toList();
      case 1:
        return _allItems.where((e) => e.isBlind).toList();
      default:
        final categoryMap = {
          2: 'anime',
          3: 'love',
          4: 'simple',
          5: 'birthday',
          6: 'food',
          7: 'animal',
          8: 'christmas',
        };
        final category = categoryMap[selectedMain.value];
        if (category == null) {
          return _allItems.where((e) => !e.isBlind).toList();
        }
        return _allItems
            .where((e) => e.category == category && !e.isBlind)
            .toList();
    }
  }
}
