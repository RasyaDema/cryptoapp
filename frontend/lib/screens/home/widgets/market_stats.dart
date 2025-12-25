import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/crypto_provider.dart';
import '../../../models/crypto_model.dart';
import 'market_header.dart';
import 'market_metrics_cards.dart';
import 'top_movers_widget.dart';
import 'market_distribution_chart.dart';
import 'volume_trend_chart.dart';

class MarketStats extends StatefulWidget {
  const MarketStats({super.key});

  @override
  State<MarketStats> createState() => _MarketStatsState();
}

class _MarketStatsState extends State<MarketStats> {
  DateTime _lastUpdated = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final cryptoProvider = Provider.of<CryptoProvider>(context);
    final cryptoList = cryptoProvider.cryptoList;

    if (cryptoList.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Text('No data available'),
        ),
      );
    }

    final totalMarketCap = cryptoList.fold<double>(
      0,
      (sum, crypto) => sum + crypto.marketCap,
    );

    final totalVolume = cryptoList.fold<double>(
      0,
      (sum, crypto) => sum + crypto.totalVolume,
    );

    final gainersCount = cryptoList.where((c) => c.priceChangePercentage24h > 0).length;
    final losersCount = cryptoList.where((c) => c.priceChangePercentage24h < 0).length;

    final sortedByGainers = List<CryptoModel>.from(cryptoList)
      ..sort((a, b) => b.priceChangePercentage24h.compareTo(a.priceChangePercentage24h));
    final topGainers = sortedByGainers.where((c) => c.priceChangePercentage24h > 0).take(5).toList();
    final topLosers = sortedByGainers.reversed.where((c) => c.priceChangePercentage24h < 0).take(5).toList();

    final btcMarketCap = cryptoList.firstWhere(
      (c) => c.symbol.toLowerCase() == 'btc',
      orElse: () => cryptoList.first,
    ).marketCap;
    final btcDominance = (btcMarketCap / totalMarketCap) * 100;

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        MarketHeader(
          lastUpdated: _lastUpdated,
          onRefresh: () async {
            await cryptoProvider.refreshCryptoList();
            setState(() {
              _lastUpdated = DateTime.now();
            });
          },
        ),
        MarketMetricsCards(
          totalMarketCap: totalMarketCap,
          totalVolume: totalVolume,
          totalCryptos: cryptoList.length,
          gainersCount: gainersCount,
          losersCount: losersCount,
          btcDominance: btcDominance,
        ),
        const SizedBox(height: 8),
        TopMoversWidget(
          gainers: topGainers,
          losers: topLosers,
        ),
        const SizedBox(height: 8),
        MarketDistributionChart(cryptoList: cryptoList),
        const SizedBox(height: 8),
        VolumeTrendChart(cryptoList: cryptoList),
      ],
    );
  }
}
