import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../db_pixie_berry/db_pixie_berry_entity.dart';
import '../../db_pixie_berry/db_pixie_berry_service.dart';
import '../../utils/index.dart';
class PaletteEntry {
  final int number;
  Color color;
  PaletteEntry({required this.number, required this.color});
}
class PBColoringLogic extends GetxController {
  late String imageId;
  String imageName = '';
  int gridWidth = 0;
  int gridHeight = 0;
  int totalCells = 0;
  List<List<int>> pixelGrid = [];
  List<List<bool>> paintedGrid = [];
  final defaultColors = <int, Color>{};
  final customColors = <int, Color>{}.obs;
  final paletteSorted = <PaletteEntry>[].obs;
  final progress = 0.0.obs;
  final selectedNumber = RxnInt();
  final isEditMode = false.obs;
  final showNumbers = false.obs;
  final showGestureGuide = false.obs;
  final isFavorite = false.obs;
  final isLoading = true.obs;
  final activeTool = 'brush'.obs;
  double _initialScale = 1.0;
  final isEraserMode = false.obs;
  final showColorPicker = false.obs;
  final panEnabled = true.obs;
  final repaintToken = 0.obs;
  double viewportWidth = 0;
  double viewportHeight = 0;
  final minScale = 0.5.obs;
  final maxScale = 20.0.obs;
  late TransformationController transformController;
  DbPixieBerryService get _db => Get.find<DbPixieBerryService>();
  Timer? _saveTimer;
  bool _hasUnsavedChanges = false;
  int _activePointers = 0;
  bool _isPaintingDrag = false;
  @override
  void onInit() {
    super.onInit();
    transformController = TransformationController();
    transformController.addListener(_onTransformChanged);
    final args = Get.arguments as Map<String, dynamic>? ?? {};
    imageId = (args['id'] as String?) ?? 'heart';
    _loadData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialScale = transformController.value.getMaxScaleOnAxis();
    });
  }
  void _onTransformChanged() {
    final scale = transformController.value.getMaxScaleOnAxis();
    if (_initialScale == 1.0 && scale != 1.0) {
      _initialScale = scale;
    }
    final wasEdit = isEditMode.value;
    isEditMode.value =
        scale > _initialScale * 1.05;
    showNumbers.value = isEditMode.value;
    if (showGestureGuide.value && scale != _initialScale) {
      showGestureGuide.value = false;
      _markGuideShown();
    }
    if (!wasEdit && isEditMode.value && showGestureGuide.value) {
      showGestureGuide.value = false;
      _markGuideShown();
    }
    if (!wasEdit && isEditMode.value && selectedNumber.value == null) {
      _selectNextUncompletedNumber();
    }
  }
  Future<void> _loadData() async {
    isLoading.value = true;
    try {
      final jsonStr = await rootBundle
          .loadString('assets/pixie_data/images/$imageId/mapping.json');
      final data = jsonDecode(jsonStr) as Map<String, dynamic>;
      imageName = data['name'] as String;
      gridWidth = data['width'] as int;
      gridHeight = data['height'] as int;
      totalCells = data['totalCells'] as int;
      final pixelsList = data['pixels'] as List;
      pixelGrid = pixelsList
          .map((row) => (row as List).map((v) => (v as num).toInt()).toList())
          .toList();
      final colorsMap = data['colors'] as Map<String, dynamic>;
      for (final entry in colorsMap.entries) {
        defaultColors[int.parse(entry.key)] =
            _hexToColor(entry.value as String);
      }
      paintedGrid = List.generate(
          gridHeight, (_) => List.filled(gridWidth, false, growable: false));
      final dbProgress = await _db.getColoringProgress(imageId);
      if (dbProgress != null) {
        isFavorite.value = dbProgress.isFavorite == 1;
        if (dbProgress.colorData != null) {
          _loadPaintedGrid(dbProgress.colorData!);
        }
        if (dbProgress.customColors != null) {
          _loadCustomColors(dbProgress.customColors!);
        }
        showGestureGuide.value = dbProgress.isFirstOpen == 1;
      } else {
        showGestureGuide.value = true;
      }
      await _loadTools();
      _recalculateProgress();
      _updateSortedPalette();
      _calculateScaleLimits();
    } catch (e) {
      errorToast('Failed to load image data');
    } finally {
      isLoading.value = false;
    }
  }
  void _calculateScaleLimits() {
    final maxDimension = gridWidth > gridHeight ? gridWidth : gridHeight;
    minScale.value = 0.5;
    if (maxDimension <= 30) {
      maxScale.value = 10.0;
    } else if (maxDimension <= 60) {
      maxScale.value = 15.0;
    } else if (maxDimension <= 100) {
      maxScale.value = 20.0;
    } else {
      maxScale.value = 30.0;
    }
  }
  void _loadPaintedGrid(String colorData) {
    try {
      final data = jsonDecode(colorData) as List;
      for (int r = 0; r < data.length && r < gridHeight; r++) {
        final row = data[r] as List;
        for (int c = 0; c < row.length && c < gridWidth; c++) {
          paintedGrid[r][c] = (row[c] as num).toInt() == 1;
        }
      }
    } catch (_) {}
  }
  void _loadCustomColors(String data) {
    try {
      final map = jsonDecode(data) as Map<String, dynamic>;
      for (final entry in map.entries) {
        customColors[int.parse(entry.key)] = _hexToColor(entry.value as String);
      }
    } catch (_) {}
  }
  Future<void> _loadTools() async {
  }
  void _recalculateProgress() {
    int painted = 0;
    for (int r = 0; r < gridHeight; r++) {
      for (int c = 0; c < gridWidth; c++) {
        if (pixelGrid[r][c] > 0 && paintedGrid[r][c]) painted++;
      }
    }
    progress.value = totalCells > 0 ? (painted / totalCells) * 100 : 0;
  }
  void _updateSortedPalette() {
    final entries = defaultColors.entries
        .where((e) => !_isColorCompleted(e.key))
        .toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    paletteSorted.value = entries
        .map((e) =>
            PaletteEntry(number: e.key, color: customColors[e.key] ?? e.value))
        .toList();
  }
  bool _isColorCompleted(int num) {
    for (int r = 0; r < gridHeight; r++) {
      for (int c = 0; c < gridWidth; c++) {
        if (pixelGrid[r][c] == num && !paintedGrid[r][c]) {
          return false;
        }
      }
    }
    return true;
  }
  Offset? _getCell(Offset scenePos) {
    if (viewportWidth == 0 || viewportHeight == 0) return null;
    if (gridWidth == 0 || gridHeight == 0) return null;
    final cs = min(viewportWidth / gridWidth, viewportHeight / gridHeight);
    final ox = (viewportWidth - cs * gridWidth) / 2;
    final oy = (viewportHeight - cs * gridHeight) / 2;
    final col = ((scenePos.dx - ox) / cs).floor();
    final row = ((scenePos.dy - oy) / cs).floor();
    if (row < 0 || row >= gridHeight || col < 0 || col >= gridWidth) {
      return null;
    }
    return Offset(col.toDouble(), row.toDouble());
  }
  void handlePointerDown(Offset viewportPos) {
    _activePointers++;
    if (_activePointers > 1) return;
    if (!isEditMode.value) return;
    final scenePos = transformController.toScene(viewportPos);
    final cell = _getCell(scenePos);
    if (cell == null) return;
    final col = cell.dx.toInt();
    final row = cell.dy.toInt();
    final cellNum = pixelGrid[row][col];
    if (cellNum == 0) return;
    if (isEraserMode.value) {
      _eraseAt(scenePos);
    } else if (activeTool.value == 'brush') {
      if (selectedNumber.value != null && cellNum == selectedNumber.value) {
        _isPaintingDrag = true;
        panEnabled.value = false;
        _paintAt(scenePos);
      }
    } else if (activeTool.value == 'bomb') {
      if (selectedNumber.value == null) {
        errorToast('Select a color first');
        return;
      }
      if (cellNum != selectedNumber.value) {
        return;
      }
      _applyBombEffect(row, col, cellNum);
    } else if (activeTool.value == 'magic') {
      if (selectedNumber.value == null) {
        errorToast('Select a color first');
        return;
      }
      if (cellNum != selectedNumber.value) {
        return;
      }
      _applyMagicEffect(cellNum);
    }
  }
  void handlePointerMove(Offset viewportPos) {
    if (_activePointers > 1) return;
    if (!isEditMode.value) return;
    if (!_isPaintingDrag) return;
    final scenePos = transformController.toScene(viewportPos);
    if (isEraserMode.value) {
      _eraseAt(scenePos);
    } else {
      _paintAt(scenePos);
    }
  }
  void handlePointerUp() {
    if (_activePointers > 0) _activePointers--;
    _isPaintingDrag = false;
    panEnabled.value = true;
  }
  void _paintAt(Offset scenePos) {
    if (selectedNumber.value == null) return;
    final cell = _getCell(scenePos);
    if (cell == null) return;
    final col = cell.dx.toInt();
    final row = cell.dy.toInt();
    final cellNum = pixelGrid[row][col];
    if (cellNum == 0 || cellNum != selectedNumber.value) return;
    if (paintedGrid[row][col]) return;
    paintedGrid[row][col] = true;
    repaintToken.value++;
    _recalculateProgress();
    final currentNumber = selectedNumber.value!;
    if (_isColorCompleted(currentNumber)) {
      _selectNextUncompletedNumber();
    }
    _updateSortedPalette();
    _scheduleSave();
    if (progress.value >= 100.0) _onCompleted();
  }
  void _selectNextUncompletedNumber() {
    final allNumbers = defaultColors.keys.toList()..sort();
    for (final num in allNumbers) {
      if (!_isColorCompleted(num)) {
        selectedNumber.value = num;
        return;
      }
    }
    selectedNumber.value = null;
  }
  void _eraseAt(Offset scenePos) {
    final cell = _getCell(scenePos);
    if (cell == null) return;
    final col = cell.dx.toInt();
    final row = cell.dy.toInt();
    if (!paintedGrid[row][col]) return;
    paintedGrid[row][col] = false;
    repaintToken.value++;
    _recalculateProgress();
    _updateSortedPalette();
    _scheduleSave();
  }
  void onSelectColor(int number) {
    if (selectedNumber.value == number) {
      selectedNumber.value = null;
    } else {
      selectedNumber.value = number;
      isEraserMode.value = false;
    }
    _updateSortedPalette();
  }
  void updateCustomColor(int number, Color color) {
    customColors[number] = color;
    _updateSortedPalette();
    repaintToken.value++;
    _scheduleSave();
  }
  void resetCustomColor(int number) {
    customColors.remove(number);
    _updateSortedPalette();
    repaintToken.value++;
    _scheduleSave();
  }
  Color getColorForNumber(int num) {
    return customColors[num] ?? defaultColors[num] ?? Colors.grey;
  }
  void onBrushTap() {
    if (activeTool.value == 'brush' && !isEraserMode.value) {
      return;
    }
    activeTool.value = 'brush';
    isEraserMode.value = false;
    if (selectedNumber.value == null) {
      _selectNextUncompletedNumber();
    }
  }
  void onBombTap() {
    if (activeTool.value == 'bomb') {
      activeTool.value = 'brush';
    } else {
      activeTool.value = 'bomb';
      isEraserMode.value = false;
      if (selectedNumber.value == null) {
        _selectNextUncompletedNumber();
      }
    }
  }
  void onMagicTap() {
    if (activeTool.value == 'magic') {
      activeTool.value = 'brush';
    } else {
      activeTool.value = 'magic';
      isEraserMode.value = false;
      if (selectedNumber.value == null) {
        _selectNextUncompletedNumber();
      }
    }
  }
  void _applyBombEffect(int centerRow, int centerCol, int cellNum) {
    final maxDimension = max(gridWidth, gridHeight);
    final radius =
        (maxDimension / 15).ceil();
    bool anyPainted = false;
    for (int r = 0; r < gridHeight; r++) {
      for (int c = 0; c < gridWidth; c++) {
        final dx = c - centerCol;
        final dy = r - centerRow;
        final distance = sqrt(dx * dx + dy * dy);
        if (distance <= radius &&
            pixelGrid[r][c] == cellNum &&
            !paintedGrid[r][c]) {
          paintedGrid[r][c] = true;
          anyPainted = true;
        }
      }
    }
    if (anyPainted) {
      repaintToken.value++;
      _recalculateProgress();
      if (_isColorCompleted(cellNum)) {
        _selectNextUncompletedNumber();
      }
      _updateSortedPalette();
      _scheduleSave();
      if (progress.value >= 100.0) _onCompleted();
    }
  }
  void _applyMagicEffect(int cellNum) {
    bool anyPainted = false;
    for (int r = 0; r < gridHeight; r++) {
      for (int c = 0; c < gridWidth; c++) {
        if (pixelGrid[r][c] == cellNum && !paintedGrid[r][c]) {
          paintedGrid[r][c] = true;
          anyPainted = true;
        }
      }
    }
    if (anyPainted) {
      repaintToken.value++;
      _recalculateProgress();
      _selectNextUncompletedNumber();
      _updateSortedPalette();
      _scheduleSave();
      if (progress.value >= 100.0) _onCompleted();
    }
  }
  void onToggleEraser() {
    isEraserMode.value = !isEraserMode.value;
    if (isEraserMode.value) {
      selectedNumber.value = null;
      activeTool.value = 'brush';
    }
    _updateSortedPalette();
  }
  Future<void> onFavoriteTap() async {
    try {
      final existing = await _db.getColoringProgress(imageId);
      if (existing == null) {
        final now = DateTime.now().toIso8601String();
        await _db.insertColoringProgress(ColoringProgress(
          imageId: imageId,
          completionRate: progress.value / 100,
          isFavorite: 1,
          isCompleted: 0,
          isFirstOpen: 0,
          createdAt: now,
          updatedAt: now,
        ));
        isFavorite.value = true;
      } else {
        await _db.toggleFavorite(imageId);
        isFavorite.value = !isFavorite.value;
      }
    } catch (_) {
      errorToast('Failed to update favorite');
    }
  }
  void onDismissGuide() {
    showGestureGuide.value = false;
    _markGuideShown();
  }
  Future<void> _markGuideShown() async {
    try {
      final now = DateTime.now().toIso8601String();
      final existing = await _db.getColoringProgress(imageId);
      if (existing == null) {
        await _db.insertColoringProgress(ColoringProgress(
          imageId: imageId,
          completionRate: 0.0,
          isFavorite: 0,
          isCompleted: 0,
          isFirstOpen: 0,
          createdAt: now,
          updatedAt: now,
        ));
      } else {
        final db = await _db.database;
        await db.update(
            'coloring_progress', {'is_first_open': 0, 'updated_at': now},
            where: 'image_id = ?', whereArgs: [imageId]);
      }
    } catch (_) {}
  }
  void _onCompleted() {
    _saveTimer?.cancel();
    _saveProgress();
    try {
      final allColors = <int, Color>{};
      allColors.addAll(defaultColors);
      allColors.addAll(customColors);
      Get.toNamed('/pixie_berry_result', arguments: {
        'imageId': imageId,
        'imageName': imageName,
        'pixelGrid': pixelGrid,
        'paintedGrid': paintedGrid,
        'colors': allColors,
      });
    } catch (e) {
      errorToast('Failed to show result');
    }
  }
  void _scheduleSave() {
    _hasUnsavedChanges = true;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), _saveProgress);
  }
  Future<void> _saveProgress() async {
    if (!_hasUnsavedChanges) return;
    try {
      final colorDataJson = jsonEncode(
        paintedGrid.map((row) => row.map((v) => v ? 1 : 0).toList()).toList(),
      );
      final customColorsJson = jsonEncode({
        for (final e in customColors.entries)
          e.key.toString(): _colorToHex(e.value)
      });
      final now = DateTime.now().toIso8601String();
      final rate = progress.value / 100;
      final completed = progress.value >= 100 ? 1 : 0;
      final existing = await _db.getColoringProgress(imageId);
      if (existing == null) {
        await _db.insertColoringProgress(ColoringProgress(
          imageId: imageId,
          colorData: colorDataJson,
          customColors: customColorsJson,
          completionRate: rate,
          isFavorite: isFavorite.value ? 1 : 0,
          isCompleted: completed,
          isFirstOpen: 0,
          createdAt: now,
          updatedAt: now,
        ));
      } else {
        await _db.updateColoringProgress(existing.copyWith(
          colorData: colorDataJson,
          customColors: customColorsJson,
          completionRate: rate,
          isCompleted: completed,
          isFirstOpen: 0,
          updatedAt: now,
        ));
      }
      _hasUnsavedChanges = false;
    } catch (_) {}
  }
  Color _hexToColor(String hex) {
    hex = hex.replaceFirst('#', '');
    if (hex.length == 6) hex = 'FF$hex';
    return Color(int.parse(hex, radix: 16));
  }
  String _colorToHex(Color c) {
    return '#${c.value.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }
  @override
  void onClose() {
    _saveTimer?.cancel();
    if (_hasUnsavedChanges) _saveProgress();
    transformController.removeListener(_onTransformChanged);
    transformController.dispose();
    super.onClose();
  }
}
