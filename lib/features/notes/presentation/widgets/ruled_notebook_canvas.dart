import 'package:flutter/material.dart';

class RuledNotebookCanvas extends StatelessWidget {
  final Color lineColor;
  final double topPadding;
  final double titleHeight;
  final double gapAfterTitle;
  final double bodyLineHeight;
  final bool showMargin;
  final bool isRtl;
  final Widget child;

  const RuledNotebookCanvas({
    super.key,
    required this.lineColor,
    required this.topPadding,
    required this.titleHeight,
    required this.gapAfterTitle,
    required this.bodyLineHeight,
    this.showMargin = true,
    this.isRtl = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _NotebookPainter(
        lineColor: lineColor,
        topPadding: topPadding,
        titleHeight: titleHeight,
        gapAfterTitle: gapAfterTitle,
        bodyLineHeight: bodyLineHeight,
        showMargin: showMargin,
        isRtl: isRtl,
      ),
      child: child,
    );
  }
}

class _NotebookPainter extends CustomPainter {
  final Color lineColor;
  final double topPadding;
  final double titleHeight;
  final double gapAfterTitle;
  final double bodyLineHeight;
  final bool showMargin;
  final bool isRtl;

  _NotebookPainter({
    required this.lineColor,
    required this.topPadding,
    required this.titleHeight,
    required this.gapAfterTitle,
    required this.bodyLineHeight,
    required this.showMargin,
    required this.isRtl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = lineColor.withValues(alpha: 0.16)
      ..strokeWidth = 1;

    // خط تحت التايتل مرتبط بحجمه الفعلي
    final firstLineY = topPadding + titleHeight;
    canvas.drawLine(
      Offset(0, firstLineY),
      Offset(size.width, firstLineY),
      linePaint,
    );

    // سطور الديسكربشن متزامنة مع التكبير والتصغير
    final bodyStartY = firstLineY + gapAfterTitle;
    for (double y = bodyStartY + bodyLineHeight; y < size.height; y += bodyLineHeight) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linePaint);
    }

    if (showMargin) {
      final marginPaint = Paint()
        ..color = const Color(0xFFE57373).withValues(alpha: 0.35)
        ..strokeWidth = 1.4;
      final marginX = isRtl ? size.width - 44.0 : 44.0;
      canvas.drawLine(
        Offset(marginX, 0),
        Offset(marginX, size.height),
        marginPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NotebookPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor ||
        oldDelegate.topPadding != topPadding ||
        oldDelegate.titleHeight != titleHeight ||
        oldDelegate.gapAfterTitle != gapAfterTitle ||
        oldDelegate.bodyLineHeight != bodyLineHeight ||
        oldDelegate.showMargin != showMargin ||
        oldDelegate.isRtl != isRtl;
  }
}