class OHLCData {
  final DateTime time;
  final double open;
  final double high;
  final double low;
  final double close;
  final double volume;

  OHLCData({
    required this.time,
    required this.open,
    required this.high,
    required this.low,
    required this.close,
    this.volume = 0.0,
  });

  factory OHLCData.fromJson(List<dynamic> json) {
    // CoinGecko OHLC API returns: [timestamp, open, high, low, close]
    // Volume is NOT included in the response
    if (json.length < 5) {
      throw Exception('Invalid OHLC data: expected at least 5 elements, got ${json.length}');
    }
    
    return OHLCData(
      time: DateTime.fromMillisecondsSinceEpoch(json[0] is int ? json[0] : (json[0] as num).toInt()),
      open: (json[1] as num).toDouble(),
      high: (json[2] as num).toDouble(),
      low: (json[3] as num).toDouble(),
      close: (json[4] as num).toDouble(),
      volume: json.length > 5 ? (json[5] as num?)?.toDouble() ?? 0.0 : 0.0,
    );
  }

  bool get isGreen => close >= open;
  
  @override
  String toString() {
    return 'OHLC(time: $time, O: $open, H: $high, L: $low, C: $close, V: $volume)';
  }
}
