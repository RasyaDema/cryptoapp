import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/crypto_model.dart';
import '../../models/ohlc_model.dart';
import '../../models/news_model.dart';
import '../../services/api_service.dart';
import '../../services/news_service.dart';
import '../../providers/crypto_provider.dart';
import 'widgets/trading_chart.dart';
import 'widgets/related_news_card.dart';
import 'fullscreen_trading_chart.dart';

class CryptoDetailScreen extends StatefulWidget {
  final String cryptoId;

  const CryptoDetailScreen({super.key, required this.cryptoId});

  @override
  State<CryptoDetailScreen> createState() => _CryptoDetailScreenState();
}

class _CryptoDetailScreenState extends State<CryptoDetailScreen> {
  final ApiService _apiService = ApiService();
  final NewsService _newsService = NewsService();
  CryptoDetail? _cryptoDetail;
  List<List<double>>? _chartData;
  List<OHLCData>? _ohlcData;
  List<NewsModel>? _relatedNews;
  bool _isLoading = true;
  bool _isLoadingOHLC = false;
  bool _isLoadingNews = false;
  int _selectedDays = 7;
  bool _showTradingChart = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    
    try {
      debugPrint('📊 Loading crypto detail for: ${widget.cryptoId}');
      
      // Increased delay to better handle rate limiting
      await Future.delayed(const Duration(milliseconds: 500));
      
      final detail = await _apiService.getCryptoDetail(widget.cryptoId);
      debugPrint('✅ Crypto detail loaded: ${detail.name}');
      
      // Longer delay between calls to avoid rate limiting
      await Future.delayed(const Duration(milliseconds: 500));
      
      final chartData = await _apiService.getChartData(widget.cryptoId, _selectedDays);
      debugPrint('✅ Chart data loaded: ${chartData.length} points');
      
      if (!mounted) return;
      
      setState(() {
        _cryptoDetail = detail;
        _chartData = chartData;
        _isLoading = false;
        _errorMessage = null;
      });
      
      // Load news after main data is loaded with delay
      await Future.delayed(const Duration(milliseconds: 300));
      _loadRelatedNews();
    } catch (e, stackTrace) {
      debugPrint('❌ Error loading crypto data: $e');
      debugPrint('Stack trace: $stackTrace');
      
      if (!mounted) return;
      
      setState(() {
        _isLoading = false;
        _errorMessage = _getErrorMessage(e);
      });
    }
  }
  
  String _getErrorMessage(dynamic error) {
    final errorStr = error.toString().toLowerCase();
    if (errorStr.contains('rate limit') || errorStr.contains('429')) {
      return 'Too many requests. Please wait a moment.';
    } else if (errorStr.contains('network') || errorStr.contains('socket')) {
      return 'Network error. Check your connection.';
    } else if (errorStr.contains('timeout')) {
      return 'Request timeout. Please try again.';
    } else {
      return 'Failed to load data. Please try again.';
    }
  }

  Future<void> _loadRelatedNews() async {
    if (_cryptoDetail == null) return;
    
    setState(() => _isLoadingNews = true);
    try {
      final news = await _newsService.fetchNewsByCrypto(_cryptoDetail!.symbol);
      setState(() {
        _relatedNews = news;
        _isLoadingNews = false;
      });
    } catch (e) {
      setState(() => _isLoadingNews = false);
    }
  }

  Future<void> _loadOHLCData() async {
    setState(() => _isLoadingOHLC = true);
    try {
      debugPrint('Loading OHLC data for ${widget.cryptoId}, days: $_selectedDays');
      final ohlcData = await _apiService.getOHLCData(widget.cryptoId, _selectedDays);
      debugPrint('OHLC data loaded: ${ohlcData.length} candles');
      setState(() {
        _ohlcData = ohlcData;
        _isLoadingOHLC = false;
      });
    } catch (e) {
      debugPrint('Error loading OHLC: $e');
      setState(() => _isLoadingOHLC = false);
    }
  }

  void _toggleChartView() {
    setState(() {
      _showTradingChart = !_showTradingChart;
      if (_showTradingChart && _ohlcData == null) {
        _loadOHLCData();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cryptoProvider = Provider.of<CryptoProvider>(context);
    final isFavorite = cryptoProvider.isFavorite(widget.cryptoId);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _cryptoDetail == null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 80,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 24),
                        Text(
                          _errorMessage ?? 'Failed to load data',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[700],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Please check your internet connection\nand try again',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton.icon(
                          onPressed: _loadData,
                          icon: const Icon(Icons.refresh, size: 20),
                          label: Text(
                            'Retry',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1a237e),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 32,
                              vertical: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text(
                            'Go Back',
                            style: GoogleFonts.poppins(
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : CustomScrollView(
                  slivers: [
                    _buildAppBar(isFavorite, cryptoProvider),
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          _buildPriceSection(),
                          _buildChartSection(),
                          _buildStatsSection(),
                          _buildAboutSection(),
                          _buildRelatedNewsSection(),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildAppBar(bool isFavorite, CryptoProvider provider) {
    final isPositive = _cryptoDetail!.priceChangePercentage24h >= 0;

    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: const Color(0xFF1a237e),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        IconButton(
          icon: Icon(
            isFavorite ? Icons.star : Icons.star_border,
            color: isFavorite ? Colors.amber : Colors.white,
          ),
          onPressed: () {
            provider.toggleFavorite(widget.cryptoId);
          },
        ),
        IconButton(
          icon: const Icon(Icons.share),
          onPressed: () {},
        ),
      ],
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF1a237e),
                const Color(0xFF0d47a1),
              ],
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                CachedNetworkImage(
                  imageUrl: _cryptoDetail!.image,
                  width: 64,
                  height: 64,
                  placeholder: (context, url) => const CircularProgressIndicator(),
                ),
                const SizedBox(height: 12),
                Text(
                  _cryptoDetail!.name,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _cryptoDetail!.symbol,
                      style: GoogleFonts.poppins(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isPositive
                            ? Colors.green.withOpacity(0.2)
                            : Colors.red.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${isPositive ? '+' : ''}${_cryptoDetail!.priceChangePercentage24h.toStringAsFixed(2)}%',
                        style: GoogleFonts.poppins(
                          color: isPositive ? Colors.greenAccent : Colors.redAccent,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPriceSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Current Price',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '\$${NumberFormat('#,##0.00').format(_cryptoDetail!.currentPrice)}',
            style: GoogleFonts.poppins(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildPriceInfo('24h High', _cryptoDetail!.high24h),
              Container(width: 1, height: 40, color: Colors.grey[300]),
              _buildPriceInfo('24h Low', _cryptoDetail!.low24h),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceInfo(String label, double value) {
    return Column(
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '\$${NumberFormat('#,##0.00').format(value)}',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildChartSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    _showTradingChart ? 'Trading Chart' : 'Price Chart',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(
                      _showTradingChart ? Icons.show_chart : Icons.candlestick_chart,
                      color: const Color(0xFF1a237e),
                      size: 20,
                    ),
                    onPressed: _toggleChartView,
                    tooltip: _showTradingChart ? 'Show Line Chart' : 'Show Trading Chart',
                  ),
                  if (_showTradingChart && _ohlcData != null && _ohlcData!.isNotEmpty)
                    IconButton(
                      icon: const Icon(
                        Icons.fullscreen,
                        color: Color(0xFF6C5CE7),
                        size: 24,
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FullscreenTradingChart(
                              cryptoId: widget.cryptoId,
                              cryptoName: _cryptoDetail!.name,
                              symbol: _cryptoDetail!.symbol,
                              currentPrice: _cryptoDetail!.currentPrice,
                            ),
                          ),
                        );
                      },
                      tooltip: 'Fullscreen Chart',
                    ),
                ],
              ),
              Row(
                children: [
                  _buildTimeButton('1D', 1),
                  _buildTimeButton('7D', 7),
                  _buildTimeButton('30D', 30),
                  _buildTimeButton('1Y', 365),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_showTradingChart)
            _isLoadingOHLC
                ? const SizedBox(
                    height: 300,
                    child: Center(child: CircularProgressIndicator()),
                  )
                : _ohlcData != null && _ohlcData!.isNotEmpty
                    ? TradingChart(
                        data: _ohlcData!,
                        cryptoName: _cryptoDetail!.name,
                      )
                    : SizedBox(
                        height: 300,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.candlestick_chart,
                                size: 48,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Trading chart unavailable',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'OHLC data not available for this timeframe',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey[500],
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _loadOHLCData,
                                icon: const Icon(Icons.refresh, size: 18),
                                label: const Text('Retry'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1a237e),
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
          else if (_chartData != null && _chartData!.isNotEmpty)
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(show: false),
                  titlesData: FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: _chartData!.asMap().entries.map((entry) {
                        return FlSpot(
                          entry.key.toDouble(),
                          entry.value[1],
                        );
                      }).toList(),
                      isCurved: true,
                      color: _cryptoDetail!.priceChangePercentage24h >= 0
                          ? Colors.green
                          : Colors.red,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: (_cryptoDetail!.priceChangePercentage24h >= 0
                                ? Colors.green
                                : Colors.red)
                            .withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimeButton(String label, int days) {
    final isSelected = _selectedDays == days;
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedDays = days;
            _ohlcData = null;
          });
          _loadData();
          if (_showTradingChart) {
            _loadOHLCData();
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF1a237e) : Colors.grey[200],
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isSelected ? Colors.white : Colors.grey[700],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsSection() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Market Stats',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildStatRow('Market Cap', '\$${_formatLargeNumber(_cryptoDetail!.marketCap)}'),
          _buildStatRow('Market Cap Rank', '#${_cryptoDetail!.marketCapRank}'),
          _buildStatRow('24h Volume', '\$${_formatLargeNumber(_cryptoDetail!.totalVolume)}'),
          _buildStatRow('Circulating Supply', _formatLargeNumber(_cryptoDetail!.circulatingSupply)),
          if (_cryptoDetail!.totalSupply != null)
            _buildStatRow('Total Supply', _formatLargeNumber(_cryptoDetail!.totalSupply!)),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutSection() {
    if (_cryptoDetail!.description.isEmpty) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'About ${_cryptoDetail!.name}',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _cryptoDetail!.description
                .replaceAll(RegExp(r'<[^>]*>'), '')
                .replaceAll('&nbsp;', ' '),
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.5,
            ),
            maxLines: 6,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildRelatedNewsSection() {
    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.newspaper,
                    size: 20,
                    color: const Color(0xFF1a237e),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Related News',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (_relatedNews != null && _relatedNews!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1a237e).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${_relatedNews!.length}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1a237e),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoadingNews)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_relatedNews == null || _relatedNews!.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(
                      Icons.article_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No related news available',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            )
          else
            Column(
              children: _relatedNews!.map((news) {
                return RelatedNewsCard(news: news);
              }).toList(),
            ),
        ],
      ),
    );
  }

  String _formatLargeNumber(double number) {
    if (number >= 1e12) {
      return '${(number / 1e12).toStringAsFixed(2)}T';
    } else if (number >= 1e9) {
      return '${(number / 1e9).toStringAsFixed(2)}B';
    } else if (number >= 1e6) {
      return '${(number / 1e6).toStringAsFixed(2)}M';
    } else if (number >= 1e3) {
      return '${(number / 1e3).toStringAsFixed(2)}K';
    }
    return NumberFormat('#,##0').format(number);
  }
}
