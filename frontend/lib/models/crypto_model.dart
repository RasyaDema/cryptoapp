class CryptoModel {
  final String id;
  final String symbol;
  final String name;
  final String image;
  final double currentPrice;
  final double marketCap;
  final int marketCapRank;
  final double totalVolume;
  final double priceChangePercentage24h;
  final double? priceChangePercentage7d;
  final double? high24h;
  final double? low24h;

  CryptoModel({
    required this.id,
    required this.symbol,
    required this.name,
    required this.image,
    required this.currentPrice,
    required this.marketCap,
    required this.marketCapRank,
    required this.totalVolume,
    required this.priceChangePercentage24h,
    this.priceChangePercentage7d,
    this.high24h,
    this.low24h,
  });

  factory CryptoModel.fromJson(Map<String, dynamic> json) {
    return CryptoModel(
      id: json['id'] ?? '',
      symbol: (json['symbol'] ?? '').toString().toUpperCase(),
      name: json['name'] ?? '',
      image: json['image'] ?? '',
      currentPrice: (json['current_price'] ?? 0).toDouble(),
      marketCap: (json['market_cap'] ?? 0).toDouble(),
      marketCapRank: json['market_cap_rank'] ?? 0,
      totalVolume: (json['total_volume'] ?? 0).toDouble(),
      priceChangePercentage24h: (json['price_change_percentage_24h'] ?? 0).toDouble(),
      priceChangePercentage7d: json['price_change_percentage_7d']?.toDouble(),
      high24h: json['high_24h']?.toDouble(),
      low24h: json['low_24h']?.toDouble(),
    );
  }
}

class CryptoDetail {
  final String id;
  final String symbol;
  final String name;
  final String description;
  final String image;
  final double currentPrice;
  final double marketCap;
  final int marketCapRank;
  final double totalVolume;
  final double high24h;
  final double low24h;
  final double priceChange24h;
  final double priceChangePercentage24h;
  final double circulatingSupply;
  final double? totalSupply;

  CryptoDetail({
    required this.id,
    required this.symbol,
    required this.name,
    required this.description,
    required this.image,
    required this.currentPrice,
    required this.marketCap,
    required this.marketCapRank,
    required this.totalVolume,
    required this.high24h,
    required this.low24h,
    required this.priceChange24h,
    required this.priceChangePercentage24h,
    required this.circulatingSupply,
    this.totalSupply,
  });

  factory CryptoDetail.fromJson(Map<String, dynamic> json) {
    return CryptoDetail(
      id: json['id'] ?? '',
      symbol: (json['symbol'] ?? '').toString().toUpperCase(),
      name: json['name'] ?? '',
      description: json['description']?['en'] ?? '',
      image: json['image']?['large'] ?? '',
      currentPrice: (json['market_data']?['current_price']?['usd'] ?? 0).toDouble(),
      marketCap: (json['market_data']?['market_cap']?['usd'] ?? 0).toDouble(),
      marketCapRank: json['market_cap_rank'] ?? 0,
      totalVolume: (json['market_data']?['total_volume']?['usd'] ?? 0).toDouble(),
      high24h: (json['market_data']?['high_24h']?['usd'] ?? 0).toDouble(),
      low24h: (json['market_data']?['low_24h']?['usd'] ?? 0).toDouble(),
      priceChange24h: (json['market_data']?['price_change_24h'] ?? 0).toDouble(),
      priceChangePercentage24h: (json['market_data']?['price_change_percentage_24h'] ?? 0).toDouble(),
      circulatingSupply: (json['market_data']?['circulating_supply'] ?? 0).toDouble(),
      totalSupply: json['market_data']?['total_supply']?.toDouble(),
    );
  }
}
