import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../../models/ohlc_model.dart';
import '../../services/api_service.dart';

class FullscreenTradingChart extends StatefulWidget {
  final String cryptoId;
  final String cryptoName;
  final String symbol;
  final double currentPrice;

  const FullscreenTradingChart({
    super.key,
    required this.cryptoId,
    required this.cryptoName,
    required this.symbol,
    required this.currentPrice,
  });

  @override
  State<FullscreenTradingChart> createState() => _FullscreenTradingChartState();
}

class _FullscreenTradingChartState extends State<FullscreenTradingChart> {
  final ApiService _apiService = ApiService();
  
  // Chart data
  List<OHLCData> _ohlcData = [];
  bool _isLoading = true;
  String? _error;
  
  // Timeframe selection
  String _selectedTimeframe = '1D';
  final List<Map<String, dynamic>> _timeframes = [
    {'label': '1H', 'days': 1, 'interval': 'hourly'},
    {'label': '4H', 'days': 1, 'interval': '4hourly'},
    {'label': '1D', 'days': 1, 'interval': 'daily'},
    {'label': '7D', 'days': 7, 'interval': 'daily'},
    {'label': '30D', 'days': 30, 'interval': 'daily'},
    {'label': '90D', 'days': 90, 'interval': 'daily'},
    {'label': '1Y', 'days': 365, 'interval': 'daily'},
  ];
  
  // Zoom and pan controls
  double _scaleFactor = 1.0;
  double _previousScaleFactor = 1.0;
  Offset _panOffset = Offset.zero;
  Offset _previousPanOffset = Offset.zero;
  
  // Chart interaction
  double? _selectedPrice;
  DateTime? _selectedTime;
  int? _hoveredIndex;
  
  @override
  void initState() {
    super.initState();
    _loadChartData();
  }
  
  Future<void> _loadChartData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    
    try {
      final timeframe = _timeframes.firstWhere((t) => t['label'] == _selectedTimeframe);
      final days = timeframe['days'] as int;
      
      final data = await _apiService.getOHLCData(widget.cryptoId, days);
      
      if (mounted) {
        setState(() {
          _ohlcData = data;
          _isLoading = false;
          // Reset zoom when changing timeframe
          _scaleFactor = 1.0;
          _previousScaleFactor = 1.0;
          _panOffset = Offset.zero;
          _previousPanOffset = Offset.zero;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _isLoading = false;
        });
      }
    }
  }
  
  void _handleScaleStart(ScaleStartDetails details) {
    _previousScaleFactor = _scaleFactor;
    _previousPanOffset = _panOffset;
  }
  
  void _handleScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // Handle zoom (pinch gesture)
      _scaleFactor = (_previousScaleFactor * details.scale).clamp(0.5, 5.0);
      
      // Handle pan (drag gesture)
      if (details.scale == 1.0) {
        _panOffset = _previousPanOffset + details.focalPointDelta;
      }
    });
  }
  
  void _zoomIn() {
    setState(() {
      _scaleFactor = (_scaleFactor * 1.2).clamp(0.5, 5.0);
    });
  }
  
  void _zoomOut() {
    setState(() {
      _scaleFactor = (_scaleFactor / 1.2).clamp(0.5, 5.0);
    });
  }
  
  void _resetZoom() {
    setState(() {
      _scaleFactor = 1.0;
      _previousScaleFactor = 1.0;
      _panOffset = Offset.zero;
      _previousPanOffset = Offset.zero;
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1F3A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A1F3A),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.cryptoName,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              widget.symbol.toUpperCase(),
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.zoom_out, color: Colors.white),
            onPressed: _zoomOut,
            tooltip: 'Zoom Out',
          ),
          IconButton(
            icon: const Icon(Icons.zoom_in, color: Colors.white),
            onPressed: _zoomIn,
            tooltip: 'Zoom In',
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _resetZoom,
            tooltip: 'Reset Zoom',
          ),
        ],
      ),
      body: Column(
        children: [
          // Price Info Header
          _buildPriceHeader(),
          
          // Timeframe Selector
          _buildTimeframeSelector(),
          
          // Chart Area
          Expanded(
            child: _buildChartArea(),
          ),
          
          // Zoom Controls (Bottom)
          _buildZoomIndicator(),
        ],
      ),
    );
  }
  
  Widget _buildPriceHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '\$${(_selectedPrice ?? widget.currentPrice).toStringAsFixed(2)}',
            style: GoogleFonts.poppins(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          if (_selectedTime != null)
            Text(
              DateFormat('MMM dd, yyyy HH:mm').format(_selectedTime!),
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.white60,
              ),
            ),
        ],
      ),
    );
  }
  
  Widget _buildTimeframeSelector() {
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: _timeframes.map((timeframe) {
          final isSelected = timeframe['label'] == _selectedTimeframe;
          
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: InkWell(
                onTap: () {
                  setState(() {
                    _selectedTimeframe = timeframe['label'];
                  });
                  _loadChartData();
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? const Color(0xFF6C5CE7) 
                        : Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected 
                          ? const Color(0xFF6C5CE7) 
                          : Colors.white.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      timeframe['label'],
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isSelected ? Colors.white : Colors.white70,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
  
  Widget _buildChartArea() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFF6C5CE7),
        ),
      );
    }
    
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              'Failed to load chart',
              style: GoogleFonts.poppins(color: Colors.white70),
            ),
            const SizedBox(height: 8),
            ElevatedButton(
              onPressed: _loadChartData,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    
    if (_ohlcData.isEmpty) {
      return Center(
        child: Text(
          'No chart data available',
          style: GoogleFonts.poppins(color: Colors.white70),
        ),
      );
    }
    
    return GestureDetector(
      onScaleStart: _handleScaleStart,
      onScaleUpdate: _handleScaleUpdate,
      child: Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withOpacity(0.1),
            width: 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: _buildCandlestickChart(),
        ),
      ),
    );
  }
  
  Widget _buildCandlestickChart() {
    final maxPrice = _ohlcData.map((e) => e.high).reduce((a, b) => a > b ? a : b);
    final minPrice = _ohlcData.map((e) => e.low).reduce((a, b) => a < b ? a : b);
    final priceRange = maxPrice - minPrice;
    final padding = priceRange * 0.1;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        
        // Apply zoom to candle width - start with wider base width
        final baseItemWidth = (width / 30).clamp(10.0, double.infinity); // Show ~30 candles at 100% zoom
        final zoomedItemWidth = baseItemWidth * _scaleFactor;
        final totalWidth = zoomedItemWidth * _ohlcData.length;
        
        return Listener(
          onPointerSignal: (pointerSignal) {
            if (pointerSignal is PointerScrollEvent) {
              setState(() {
                // Scroll down = zoom out, scroll up = zoom in
                final delta = pointerSignal.scrollDelta.dy;
                if (delta > 0) {
                  // Scroll down - zoom out
                  _scaleFactor = (_scaleFactor / 1.1).clamp(0.5, 5.0);
                } else if (delta < 0) {
                  // Scroll up - zoom in
                  _scaleFactor = (_scaleFactor * 1.1).clamp(0.5, 5.0);
                }
              });
            }
          },
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: totalWidth,
              height: height,
              child: GestureDetector(
              onTapDown: (details) {
                final index = (details.localPosition.dx / zoomedItemWidth).floor();
                if (index >= 0 && index < _ohlcData.length) {
                  setState(() {
                    _hoveredIndex = index;
                    _selectedPrice = _ohlcData[index].close;
                    _selectedTime = _ohlcData[index].time;
                  });
                }
              },
              onPanUpdate: (details) {
                final index = (details.localPosition.dx / zoomedItemWidth).floor();
                if (index >= 0 && index < _ohlcData.length) {
                  setState(() {
                    _hoveredIndex = index;
                    _selectedPrice = _ohlcData[index].close;
                    _selectedTime = _ohlcData[index].time;
                  });
                }
              },
                child: CustomPaint(
                  size: Size(totalWidth, height),
                  painter: CandlestickPainter(
                    data: _ohlcData,
                    maxPrice: maxPrice + padding,
                    minPrice: minPrice - padding,
                    hoveredIndex: _hoveredIndex,
                    scaleFactor: _scaleFactor,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildZoomIndicator() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.zoom_out, color: Colors.white60, size: 16),
              const SizedBox(width: 8),
              Container(
                width: 100,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: FractionallySizedBox(
                  widthFactor: (_scaleFactor - 0.5) / 4.5,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C5CE7),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.zoom_in, color: Colors.white60, size: 16),
              const SizedBox(width: 16),
              Text(
                '${(_scaleFactor * 100).toInt()}%',
                style: GoogleFonts.poppins(
                  color: Colors.white60,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Use scroll wheel or pinch to zoom • Drag to navigate',
            style: GoogleFonts.poppins(
              color: Colors.white38,
              fontSize: 10,
              fontStyle: FontStyle.italic,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// Custom painter for candlestick chart
class CandlestickPainter extends CustomPainter {
  final List<OHLCData> data;
  final double maxPrice;
  final double minPrice;
  final int? hoveredIndex;
  final double scaleFactor;

  CandlestickPainter({
    required this.data,
    required this.maxPrice,
    required this.minPrice,
    this.hoveredIndex,
    required this.scaleFactor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final priceRange = maxPrice - minPrice;
    final itemWidth = size.width / data.length;
    final candleWidth = (itemWidth * 0.6).clamp(1.0, double.infinity);
    
    for (int i = 0; i < data.length; i++) {
      final candle = data[i];
      final x = i * itemWidth + itemWidth / 2;
      
      final isGreen = candle.close >= candle.open;
      final color = isGreen ? Colors.green : Colors.red;
      final isHovered = i == hoveredIndex;
      
      // Calculate positions
      final highY = size.height - ((candle.high - minPrice) / priceRange * size.height);
      final lowY = size.height - ((candle.low - minPrice) / priceRange * size.height);
      final openY = size.height - ((candle.open - minPrice) / priceRange * size.height);
      final closeY = size.height - ((candle.close - minPrice) / priceRange * size.height);
      
      // Draw wick (high-low line)
      final wickPaint = Paint()
        ..color = isHovered ? color.withOpacity(1.0) : color.withOpacity(0.8)
        ..strokeWidth = isHovered ? 2 : 1
        ..style = PaintingStyle.stroke;
      
      canvas.drawLine(
        Offset(x, highY),
        Offset(x, lowY),
        wickPaint,
      );
      
      // Draw body (open-close rectangle)
      final bodyPaint = Paint()
        ..color = isHovered ? color.withOpacity(1.0) : color.withOpacity(0.9)
        ..style = PaintingStyle.fill;
      
      final bodyRect = Rect.fromLTRB(
        x - candleWidth / 2,
        openY < closeY ? openY : closeY,
        x + candleWidth / 2,
        openY > closeY ? openY : closeY,
      );
      
      canvas.drawRect(bodyRect, bodyPaint);
      
      // Draw border for hollow candles when open == close
      if ((openY - closeY).abs() < 1) {
        final borderPaint = Paint()
          ..color = color
          ..strokeWidth = 1
          ..style = PaintingStyle.stroke;
        canvas.drawLine(
          Offset(x - candleWidth / 2, openY),
          Offset(x + candleWidth / 2, openY),
          borderPaint,
        );
      }
    }
    
    // Draw hover crosshair
    if (hoveredIndex != null && hoveredIndex! >= 0 && hoveredIndex! < data.length) {
      final x = hoveredIndex! * itemWidth + itemWidth / 2;
      final candle = data[hoveredIndex!];
      final closeY = size.height - ((candle.close - minPrice) / priceRange * size.height);
      
      final crosshairPaint = Paint()
        ..color = Colors.white.withOpacity(0.3)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke;
      
      // Vertical line
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        crosshairPaint,
      );
      
      // Horizontal line
      canvas.drawLine(
        Offset(0, closeY),
        Offset(size.width, closeY),
        crosshairPaint,
      );
    }
  }

  @override
  bool shouldRepaint(CandlestickPainter oldDelegate) {
    return oldDelegate.data != data ||
        oldDelegate.hoveredIndex != hoveredIndex ||
        oldDelegate.scaleFactor != scaleFactor;
  }
}
