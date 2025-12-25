import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class MarketMetricsCards extends StatelessWidget {
  final double totalMarketCap;
  final double totalVolume;
  final int totalCryptos;
  final int gainersCount;
  final int losersCount;
  final double btcDominance;

  const MarketMetricsCards({
    super.key,
    required this.totalMarketCap,
    required this.totalVolume,
    required this.totalCryptos,
    required this.gainersCount,
    required this.losersCount,
    required this.btcDominance,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'Total Market Cap',
                  '\$${_formatLargeNumber(totalMarketCap)}',
                  Icons.account_balance_wallet_outlined,
                  const Color(0xFF1a237e),
                  const Color(0xFF1a237e),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  '24h Volume',
                  '\$${_formatLargeNumber(totalVolume)}',
                  Icons.bar_chart,
                  const Color(0xFF0d47a1),
                  const Color(0xFF0d47a1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'BTC Dominance',
                  '${btcDominance.toStringAsFixed(1)}%',
                  Icons.currency_bitcoin,
                  const Color(0xFFF7931A),
                  const Color(0xFFF7931A),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  'Total Cryptos',
                  totalCryptos.toString(),
                  Icons.grid_view_rounded,
                  const Color(0xFF1976d2),
                  const Color(0xFF1976d2),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'Gainers',
                  gainersCount.toString(),
                  Icons.arrow_upward_rounded,
                  Colors.green,
                  Colors.green,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  'Losers',
                  losersCount.toString(),
                  Icons.arrow_downward_rounded,
                  Colors.red,
                  Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(
    String label,
    String value,
    IconData icon,
    Color color,
    Color iconColor,
  ) {
    return Container(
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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey[600],
            ),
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
