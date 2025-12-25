import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../../models/ohlc_model.dart';

class TradingChart extends StatefulWidget {
  final List<OHLCData> data;
  final String cryptoName;

  const TradingChart({
    super.key,
    required this.data,
    required this.cryptoName,
  });

  @override
  State<TradingChart> createState() => _TradingChartState();
}

class _TradingChartState extends State<TradingChart> {
  double? _selectedPrice;
  DateTime? _selectedTime;
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    if (widget.data.isEmpty) {
      return const Center(child: Text('No data available'));
    }

    final maxPrice = widget.data.map((e) => e.high).reduce((a, b) => a > b ? a : b);
    final minPrice = widget.data.map((e) => e.low).reduce((a, b) => a < b ? a : b);
    final priceRange = maxPrice - minPrice;
    final padding = priceRange * 0.1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_selectedPrice != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '\$${_selectedPrice!.toStringAsFixed(2)}',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    if (_selectedTime != null)
                      Text(
                        DateFormat('MMM dd, yyyy HH:mm').format(_selectedTime!),
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        Container(
          height: 300,
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final candleWidth = constraints.maxWidth / widget.data.length;
              final chartHeight = constraints.maxHeight;

              return GestureDetector(
                onTapDown: (details) {
                  final index = (details.localPosition.dx / candleWidth).floor();
                  if (index >= 0 && index < widget.data.length) {
                    setState(() {
                      _hoveredIndex = index;
                      _selectedPrice = widget.data[index].close;
                      _selectedTime = widget.data[index].time;
                    });
                  }
                },
                onPanUpdate: (details) {
                  final index = (details.localPosition.dx / candleWidth).floor();
                  if (index >= 0 && index < widget.data.length) {
                    setState(() {
                      _hoveredIndex = index;
                      _selectedPrice = widget.data[index].close;
                      _selectedTime = widget.data[index].time;
                    });
                  }
                },
                child: CustomPaint(
                  size: Size(constraints.maxWidth, chartHeight),
                  painter: CandlestickPainter(
                    data: widget.data,
                    maxPrice: maxPrice + padding,
                    minPrice: minPrice - padding,
                    hoveredIndex: _hoveredIndex,
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        _buildLegend(),
      ],
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildLegendItem('Bullish', Colors.green),
        _buildLegendItem('Bearish', Colors.red),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}

class CandlestickPainter extends CustomPainter {
  final List<OHLCData> data;
  final double maxPrice;
  final double minPrice;
  final int? hoveredIndex;

  CandlestickPainter({
    required this.data,
    required this.maxPrice,
    required this.minPrice,
    this.hoveredIndex,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final priceRange = maxPrice - minPrice;
    final candleWidth = size.width / data.length;
    final candleBodyWidth = candleWidth * 0.6;

    for (int i = 0; i < data.length; i++) {
      final candle = data[i];
      final isGreen = candle.close >= candle.open;
      final color = isGreen ? Colors.green : Colors.red;
      final isHovered = hoveredIndex == i;

      final x = i * candleWidth + candleWidth / 2;

      final highY = size.height - ((candle.high - minPrice) / priceRange * size.height);
      final lowY = size.height - ((candle.low - minPrice) / priceRange * size.height);
      final openY = size.height - ((candle.open - minPrice) / priceRange * size.height);
      final closeY = size.height - ((candle.close - minPrice) / priceRange * size.height);

      final wickPaint = Paint()
        ..color = color.withOpacity(isHovered ? 1.0 : 0.8)
        ..strokeWidth = isHovered ? 2 : 1
        ..style = PaintingStyle.stroke;

      canvas.drawLine(
        Offset(x, highY),
        Offset(x, lowY),
        wickPaint,
      );

      final bodyPaint = Paint()
        ..color = isHovered ? color : (isGreen ? color : color)
        ..style = isGreen ? PaintingStyle.stroke : PaintingStyle.fill
        ..strokeWidth = isHovered ? 2 : 1;

      final bodyRect = Rect.fromLTRB(
        x - candleBodyWidth / 2,
        openY < closeY ? openY : closeY,
        x + candleBodyWidth / 2,
        openY > closeY ? openY : closeY,
      );

      if (bodyRect.height < 1) {
        canvas.drawLine(
          Offset(bodyRect.left, bodyRect.top),
          Offset(bodyRect.right, bodyRect.top),
          bodyPaint,
        );
      } else {
        canvas.drawRect(bodyRect, bodyPaint);
        
        if (isGreen) {
          final fillPaint = Paint()
            ..color = Colors.white
            ..style = PaintingStyle.fill;
          canvas.drawRect(bodyRect, fillPaint);
          canvas.drawRect(bodyRect, bodyPaint);
        }
      }

      if (isHovered) {
        final crosshairPaint = Paint()
          ..color = Colors.grey.withOpacity(0.5)
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke;

        canvas.drawLine(
          Offset(0, closeY),
          Offset(size.width, closeY),
          crosshairPaint,
        );

        canvas.drawLine(
          Offset(x, 0),
          Offset(x, size.height),
          crosshairPaint,
        );

        final circlePaint = Paint()
          ..color = color
          ..style = PaintingStyle.fill;

        canvas.drawCircle(Offset(x, closeY), 4, circlePaint);
      }
    }
  }

  @override
  bool shouldRepaint(CandlestickPainter oldDelegate) {
    return oldDelegate.hoveredIndex != hoveredIndex ||
        oldDelegate.data != data;
  }
}
