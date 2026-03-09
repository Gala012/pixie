import 'dart:math';
import 'package:flutter/material.dart';
class PBPixelCanvas extends StatelessWidget {
  final List<List<int>> pixelGrid;
  final List<List<bool>> paintedGrid;
  final Map<int, Color> defaultColors;
  final Map<int, Color> customColors;
  final int? selectedNumber;
  final bool isEditMode;
  final bool showNumbers;
  final Set<String> hintCells;
  const PBPixelCanvas({
    super.key,
    required this.pixelGrid,
    required this.paintedGrid,
    required this.defaultColors,
    required this.customColors,
    this.selectedNumber,
    this.isEditMode = false,
    this.showNumbers = false,
    this.hintCells = const {},
  });
  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PixelGridPainter(
        pixelGrid: pixelGrid,
        paintedGrid: paintedGrid,
        defaultColors: defaultColors,
        customColors: customColors,
        selectedNumber: selectedNumber,
        isEditMode: isEditMode,
        showNumbers: showNumbers,
        hintCells: hintCells,
      ),
    );
  }
}
class _PixelGridPainter extends CustomPainter {
  final List<List<int>> pixelGrid;
  final List<List<bool>> paintedGrid;
  final Map<int, Color> defaultColors;
  final Map<int, Color> customColors;
  final int? selectedNumber;
  final bool isEditMode;
  final bool showNumbers;
  final Set<String> hintCells;
  _PixelGridPainter({
    required this.pixelGrid,
    required this.paintedGrid,
    required this.defaultColors,
    required this.customColors,
    this.selectedNumber,
    this.isEditMode = false,
    this.showNumbers = false,
    this.hintCells = const {},
  });
  @override
  void paint(Canvas canvas, Size size) {
    if (pixelGrid.isEmpty) return;
    final rows = pixelGrid.length;
    final cols = pixelGrid[0].length;
    final cellSize = min(size.width / cols, size.height / rows);
    final offsetX = (size.width - cellSize * cols) / 2;
    final offsetY = (size.height - cellSize * rows) / 2;
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.white,
    );
    for (int r = 0; r < rows; r++) {
      for (int c = 0; c < cols; c++) {
        final num = pixelGrid[r][c];
        if (num == 0) continue;
        final rect = Rect.fromLTWH(
          offsetX + c * cellSize,
          offsetY + r * cellSize,
          cellSize,
          cellSize,
        );
        final isPainted = paintedGrid[r][c];
        final isHint = hintCells.contains('$r,$c');
        final isSelected = num == selectedNumber;
        Color fillColor;
        if (isPainted) {
          fillColor = customColors[num] ?? defaultColors[num] ?? Colors.grey;
        } else if (isHint) {
          final base = customColors[num] ?? defaultColors[num] ?? Colors.grey;
          fillColor = base.withOpacity(0.5);
        } else if (showNumbers && isSelected) {
          fillColor = const Color(0xFFB4B4B4);
        } else if (showNumbers) {
          fillColor = Colors.white;
        } else {
          final shade = (0xDD - (num - 1) * 0x20).clamp(0x88, 0xDD);
          fillColor = Color.fromARGB(255, shade, shade, shade);
        }
        canvas.drawRect(rect, Paint()..color = fillColor);
        if (showNumbers && !isPainted && cellSize >= 2.5) {
          final tp = TextPainter(
            text: TextSpan(
              text: num.toString(),
              style: TextStyle(
                fontSize: cellSize * 0.65,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            textDirection: TextDirection.ltr,
          );
          tp.layout();
          tp.paint(
            canvas,
            Offset(
              rect.center.dx - tp.width / 2,
              rect.center.dy - tp.height / 2,
            ),
          );
        }
      }
    }
    if (isEditMode && cellSize >= 3) {
      final gridPaint = Paint()
        ..color = const Color(0xFFCCCCCC)
        ..strokeWidth = 0.3;
      for (int r = 0; r <= rows; r++) {
        canvas.drawLine(
          Offset(offsetX, offsetY + r * cellSize),
          Offset(offsetX + cols * cellSize, offsetY + r * cellSize),
          gridPaint,
        );
      }
      for (int c = 0; c <= cols; c++) {
        canvas.drawLine(
          Offset(offsetX + c * cellSize, offsetY),
          Offset(offsetX + c * cellSize, offsetY + rows * cellSize),
          gridPaint,
        );
      }
    }
  }
  @override
  bool shouldRepaint(covariant _PixelGridPainter old) => true;
}
