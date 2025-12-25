import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../models/crypto_model.dart';

class MarketDistributionChart extends StatelessWidget {
  final List<CryptoModel> cryptoList;

  const MarketDistributionChart({
    super.key,
    required this.cryptoList,
  });

  @override
  Widget build(BuildContext context) {
    if (cryptoList.isEmpty) {
      return const SizedBox.shrink();
    }

    final totalMarketCap = cryptoList.fold<double>(
      0,
      (sum, crypto) => sum + crypto.marketCap,
    );

    final topCryptos = cryptoList.take(5).toList();
    final othersMarketCap = cryptoList.skip(5).fold<double>(
      0,
      (sum, crypto) => sum + crypto.marketCap,
    );

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
            'Market Distribution',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1a237e),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: SizedBox(
                  height: 200,
                  child: PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 40,
                      sections: _buildPieChartSections(
                        topCryptos,
                        othersMarketCap,
                        totalMarketCap,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: _buildLegend(topCryptos, othersMarketCap, totalMarketCap),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<PieChartSectionData> _buildPieChartSections(
    List<CryptoModel> topCryptos,
    double othersMarketCap,
    double totalMarketCap,
  ) {
    final colors = [
      const Color(0xFF1a237e),
      const Color(0xFF0d47a1),
      const Color(0xFF1976d2),
      const Color(0xFF42a5f5),
      const Color(0xFF90caf9),
      const Color(0xFFbbdefb),
    ];

    final sections = <PieChartSectionData>[];

    for (int i = 0; i < topCryptos.length; i++) {
      final crypto = topCryptos[i];
      final percentage = (crypto.marketCap / totalMarketCap * 100);
      
      sections.add(
        PieChartSectionData(
          color: colors[i % colors.length],
          value: crypto.marketCap,
          title: '${percentage.toStringAsFixed(1)}%',
          radius: 50,
          titleStyle: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    }

    if (othersMarketCap > 0) {
      final percentage = (othersMarketCap / totalMarketCap * 100);
      sections.add(
        PieChartSectionData(
          color: colors[5],
          value: othersMarketCap,
          title: '${percentage.toStringAsFixed(1)}%',
          radius: 50,
          titleStyle: GoogleFonts.poppins(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    }

    return sections;
  }

  List<Widget> _buildLegend(
    List<CryptoModel> topCryptos,
    double othersMarketCap,
    double totalMarketCap,
  ) {
    final colors = [
      const Color(0xFF1a237e),
      const Color(0xFF0d47a1),
      const Color(0xFF1976d2),
      const Color(0xFF42a5f5),
      const Color(0xFF90caf9),
      const Color(0xFFbbdefb),
    ];

    final legends = <Widget>[];

    for (int i = 0; i < topCryptos.length; i++) {
      final crypto = topCryptos[i];
      legends.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: colors[i % colors.length],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  crypto.symbol,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (othersMarketCap > 0) {
      legends.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: colors[5],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Others',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return legends;
  }
}
