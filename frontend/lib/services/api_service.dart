
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/crypto_model.dart';
import '../models/ohlc_model.dart';

class ApiService {
  // Using CoinGecko API with optimized caching to minimize rate limits
  static const String baseUrl = 'https://api.coingecko.com/api/v3';
  
  // Aggressive caching to reduce API calls and avoid rate limiting
  static final Map<String, dynamic> _cache = {};
  static final Map<String, DateTime> _cacheTimestamps = {};
  // Long cache duration to minimize API calls (20 minutes)
  static const Duration _cacheDuration = Duration(minutes: 20);
  
  // Track last API call time to enforce rate limiting
  static DateTime? _lastApiCallTime;
  static const Duration _minTimeBetweenCalls = Duration(milliseconds: 1500);

  // Helper: Enforce rate limiting by waiting if needed
  Future<void> _enforceRateLimit() async {
    if (_lastApiCallTime != null) {
      final timeSinceLastCall = DateTime.now().difference(_lastApiCallTime!);
      if (timeSinceLastCall < _minTimeBetweenCalls) {
        final waitTime = _minTimeBetweenCalls - timeSinceLastCall;
        print('⏳ Rate limit: waiting ${waitTime.inMilliseconds}ms...');
        await Future.delayed(waitTime);
      }
    }
    _lastApiCallTime = DateTime.now();
  }

  Future<List<CryptoModel>> getCryptoList({int page = 1, int perPage = 50}) async {
    try {
      // Check cache first
      final cacheKey = 'list_${page}_$perPage';
      final cachedTimestamp = _cacheTimestamps[cacheKey];
      
      if (cachedTimestamp != null && 
          DateTime.now().difference(cachedTimestamp) < _cacheDuration) {
        final cached = _cache[cacheKey];
        if (cached != null) {
          print('📦 Using cached crypto list');
          return cached as List<CryptoModel>;
        }
      }
      
      await _enforceRateLimit();
      print('🌐 Fetching crypto list from CoinGecko...');
      
      final response = await http
          .get(Uri.parse('$baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=$perPage&page=$page&sparkline=false'))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final cryptoList = data.map((json) => CryptoModel.fromJson(json)).toList();
        
        // Cache the result
        _cache[cacheKey] = cryptoList;
        _cacheTimestamps[cacheKey] = DateTime.now();
        
        print('✅ Loaded ${data.length} cryptocurrencies (cached for 20min)');
        return cryptoList;
      } else {
        throw Exception('Failed to load crypto data (${response.statusCode})');
      }
    } catch (e) {
      print('❌ Error loading crypto list: $e');
      rethrow;
    }
  }

  Future<CryptoDetail> getCryptoDetail(String id, {int retryCount = 0}) async {
    try {
      // Check cache first
      final cacheKey = 'detail_$id';
      final cachedTimestamp = _cacheTimestamps[cacheKey];
      
      if (cachedTimestamp != null && 
          DateTime.now().difference(cachedTimestamp) < _cacheDuration) {
        final cached = _cache[cacheKey];
        if (cached != null) {
          print('📦 Using cached detail for $id');
          return cached as CryptoDetail;
        }
      }
      
      await _enforceRateLimit();
      print('🌐 Fetching fresh detail for $id from CoinGecko (attempt ${retryCount + 1})');
      
      final response = await http
          .get(Uri.parse('$baseUrl/coins/$id'))
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Request timeout');
            },
          );

      print('📡 Response status for $id: ${response.statusCode}');

      if (response.statusCode == 200) {
        final detail = CryptoDetail.fromJson(json.decode(response.body));
        
        // Cache the result
        _cache[cacheKey] = detail;
        _cacheTimestamps[cacheKey] = DateTime.now();
        
        print('✅ Successfully loaded and cached $id');
        return detail;
      } else if (response.statusCode == 429) {
        print('⚠️ Rate limit hit for $id');
        if (retryCount < 2) {
          final waitTime = Duration(seconds: (retryCount + 1) * 3);
          print('⏳ Waiting ${waitTime.inSeconds}s before retry...');
          await Future.delayed(waitTime);
          return getCryptoDetail(id, retryCount: retryCount + 1);
        }
        throw Exception('Rate limit exceeded. Please wait a moment.');
      } else {
        print('❌ API returned status ${response.statusCode} for $id');
        throw Exception('Failed to load crypto detail (${response.statusCode})');
      }
    } catch (e) {
      print('❌ Error in getCryptoDetail for $id: $e');
      
      // Retry on network errors
      if (retryCount < 2 && 
          (e.toString().contains('timeout') || 
           e.toString().contains('SocketException') ||
           e.toString().contains('ClientException') ||
           e.toString().contains('Failed to fetch'))) {
        print('🔄 Retrying due to ${e.runtimeType} (attempt ${retryCount + 2})...');
        await Future.delayed(Duration(seconds: retryCount + 1));
        return getCryptoDetail(id, retryCount: retryCount + 1);
      }
      
      rethrow;
    }
  }

  Future<List<List<double>>> getChartData(String id, int days, {int retryCount = 0}) async {
    try {
      // Check cache first
      final cacheKey = 'chart_${id}_$days';
      final cachedTimestamp = _cacheTimestamps[cacheKey];
      
      if (cachedTimestamp != null && 
          DateTime.now().difference(cachedTimestamp) < _cacheDuration) {
        final cached = _cache[cacheKey];
        if (cached != null) {
          print('📦 Using cached chart data for $id ($days days)');
          return cached as List<List<double>>;
        }
      }
      
      await _enforceRateLimit();
      print('🌐 Fetching fresh chart data for $id ($days days) from CoinGecko');
      
      final response = await http
          .get(Uri.parse('$baseUrl/coins/$id/market_chart?vs_currency=usd&days=$days'))
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Request timeout');
            },
          );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> prices = data['prices'];
        
        final chartData = prices.map((price) => [
          (price[0] as num).toDouble(),
          (price[1] as num).toDouble(),
        ]).toList();
        
        // Cache the result
        _cache[cacheKey] = chartData;
        _cacheTimestamps[cacheKey] = DateTime.now();
        
        print('✅ Successfully loaded and cached chart data for $id (${chartData.length} points)');
        return chartData;
      } else if (response.statusCode == 429) {
        print('⚠️ Rate limit hit for chart data');
        if (retryCount < 2) {
          final waitTime = Duration(seconds: (retryCount + 1) * 3);
          print('⏳ Waiting ${waitTime.inSeconds}s before retry...');
          await Future.delayed(waitTime);
          return getChartData(id, days, retryCount: retryCount + 1);
        }
        throw Exception('Rate limit exceeded. Please wait a moment.');
      } else {
        throw Exception('Failed to load chart data (${response.statusCode})');
      }
    } catch (e) {
      print('❌ Error in getChartData: $e');
      
      // Retry on network errors
      if (retryCount < 2 && 
          (e.toString().contains('timeout') || 
           e.toString().contains('SocketException') ||
           e.toString().contains('ClientException') ||
           e.toString().contains('Failed to fetch'))) {
        print('🔄 Retrying chart data (attempt ${retryCount + 2})...');
        await Future.delayed(Duration(seconds: retryCount + 1));
        return getChartData(id, days, retryCount: retryCount + 1);
      }
      
      rethrow;
    }
  }

  Future<List<CryptoModel>> searchCrypto(String query) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$baseUrl/coins/markets?vs_currency=usd&order=market_cap_desc&per_page=100&page=1&sparkline=false',
        ),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        List<CryptoModel> allCryptos = data.map((json) => CryptoModel.fromJson(json)).toList();
        
        return allCryptos.where((crypto) =>
          crypto.name.toLowerCase().contains(query.toLowerCase()) ||
          crypto.symbol.toLowerCase().contains(query.toLowerCase())
        ).toList();
      } else {
        throw Exception('Failed to search crypto');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  Future<List<OHLCData>> getOHLCData(String id, int days) async {
    try {
      // Check cache first
      final cacheKey = 'ohlc_${id}_$days';
      final cachedTimestamp = _cacheTimestamps[cacheKey];
      
      if (cachedTimestamp != null && 
          DateTime.now().difference(cachedTimestamp) < _cacheDuration) {
        final cached = _cache[cacheKey];
        if (cached != null) {
          print('📦 Using cached OHLC data for $id');
          return cached as List<OHLCData>;
        }
      }
      
      await _enforceRateLimit();
      
      // CoinGecko OHLC API only supports specific days values: 1, 7, 14, 30, 90, 180, 365
      int normalizedDays = days;
      if (days <= 1) {
        normalizedDays = 1;
      } else if (days <= 7) {
        normalizedDays = 7;
      } else if (days <= 14) {
        normalizedDays = 14;
      } else if (days <= 30) {
        normalizedDays = 30;
      } else if (days <= 90) {
        normalizedDays = 90;
      } else if (days <= 180) {
        normalizedDays = 180;
      } else {
        normalizedDays = 365;
      }

      final url = '$baseUrl/coins/$id/ohlc?vs_currency=usd&days=$normalizedDays';
      print('OHLC API URL: $url');
      
      final response = await http.get(Uri.parse(url));

      print('OHLC API Status: ${response.statusCode}');
      if (response.body.length > 0) {
        print('OHLC API Response preview: ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}...');
      }

      if (response.statusCode == 200) {
        final dynamic responseData = json.decode(response.body);
        
        if (responseData is List && responseData.isNotEmpty) {
          print('OHLC Data count: ${responseData.length}');
          print('First item type: ${responseData[0].runtimeType}');
          print('First item: ${responseData[0]}');
          print('First item length: ${responseData[0].length}');
          
          try {
            final ohlcList = responseData.map((item) {
              if (item is List && item.length >= 5) {
                return OHLCData.fromJson(item);
              } else {
                print('Invalid item format: $item (length: ${item.length})');
                throw Exception('Invalid OHLC data format: expected at least 5 elements');
              }
            }).toList();
            
            // Cache the result
            _cache[cacheKey] = ohlcList;
            _cacheTimestamps[cacheKey] = DateTime.now();
            
            print('✅ Successfully parsed ${ohlcList.length} OHLC candles (cached for 20min)');
            if (ohlcList.isNotEmpty) {
              print('Sample candle: ${ohlcList[0]}');
            }
            return ohlcList;
          } catch (e) {
            print('❌ Error parsing OHLC list: $e');
            return [];
          }
        } else {
          print('Empty or invalid OHLC response data. Type: ${responseData.runtimeType}');
          return [];
        }
      } else if (response.statusCode == 429) {
        print('Rate limit exceeded. Please try again later.');
        return [];
      } else {
        print('OHLC API failed with status: ${response.statusCode}');
        print('Error body: ${response.body}');
        return [];
      }
    } catch (e, stackTrace) {
      print('OHLC Error: $e');
      print('Stack trace: $stackTrace');
      return [];
    }
  }
}
