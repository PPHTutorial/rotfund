import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:async';
import 'dart:convert';
import 'package:logger/logger.dart';

/// IP Geolocation data model
class IPGeolocationData {
  final String ip;
  final bool isEu;
  final String? city;
  final String? region;
  final String? regionCode;
  final String? regionType;
  final String? countryName;
  final String? countryCode;
  final String? continentName;
  final String? continentCode;
  final double? latitude;
  final double? longitude;
  final String? postal;
  final String? callingCode;
  final String? flag;
  final String? emojiFlag;
  final String? emojiUnicode;
  final List<Map<String, dynamic>>? languages;
  final Map<String, dynamic>? currency;
  final Map<String, dynamic>? timeZone;
  final Map<String, dynamic>?
  residence; // Detailed address from reverse geocoding
  final double? accuracyRadius; // Location accuracy radius in meters

  IPGeolocationData({
    required this.ip,
    required this.isEu,
    this.city,
    this.region,
    this.regionCode,
    this.regionType,
    this.countryName,
    this.countryCode,
    this.continentName,
    this.continentCode,
    this.latitude,
    this.longitude,
    this.postal,
    this.callingCode,
    this.flag,
    this.emojiFlag,
    this.emojiUnicode,
    this.languages,
    this.currency,
    this.timeZone,
    this.residence,
    this.accuracyRadius,
  });

  factory IPGeolocationData.fromJson(Map<String, dynamic> json) {
    try {
      return IPGeolocationData(
        ip: json['ip']?.toString() ?? '',
        isEu: json['is_eu'] as bool? ?? false,
        city: json['city']?.toString(),
        region: json['region']?.toString(),
        regionCode: json['region_code']?.toString(),
        regionType: json['region_type']?.toString(),
        countryName: json['country_name']?.toString(),
        countryCode: json['country_code']?.toString(),
        continentName: json['continent_name']?.toString(),
        continentCode: json['continent_code']?.toString(),
        latitude: json['latitude'] != null
            ? (json['latitude'] is num
                  ? (json['latitude'] as num).toDouble()
                  : double.tryParse(json['latitude'].toString()))
            : null,
        longitude: json['longitude'] != null
            ? (json['longitude'] is num
                  ? (json['longitude'] as num).toDouble()
                  : double.tryParse(json['longitude'].toString()))
            : null,
        postal: json['postal']?.toString(),
        callingCode: json['calling_code']?.toString(),
        flag: json['flag']?.toString(),
        emojiFlag: json['emoji_flag']?.toString(),
        emojiUnicode: json['emoji_unicode']?.toString(),
        languages: json['languages'] != null
            ? (json['languages'] is List
                  ? List<Map<String, dynamic>>.from(
                      json['languages'].map((e) => e is Map ? e : {}),
                    )
                  : null)
            : null,
        currency: json['currency'] is Map
            ? Map<String, dynamic>.from(json['currency'] as Map)
            : null,
        timeZone: json['time_zone'] is Map
            ? Map<String, dynamic>.from(json['time_zone'] as Map)
            : null,
        residence: json['residence'] is Map
            ? Map<String, dynamic>.from(json['residence'] as Map)
            : null,
        accuracyRadius: json['accuracy_radius'] != null
            ? (json['accuracy_radius'] is num
                  ? (json['accuracy_radius'] as num).toDouble()
                  : double.tryParse(json['accuracy_radius'].toString()))
            : null,
      );
    } catch (e) {
      throw FormatException('Failed to parse IPGeolocationData: $e', json);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'ip': ip,
      'is_eu': isEu,
      if (city != null) 'city': city,
      if (region != null) 'region': region,
      if (regionCode != null) 'region_code': regionCode,
      if (regionType != null) 'region_type': regionType,
      if (countryName != null) 'country_name': countryName,
      if (countryCode != null) 'country_code': countryCode,
      if (continentName != null) 'continent_name': continentName,
      if (continentCode != null) 'continent_code': continentCode,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (postal != null) 'postal': postal,
      if (callingCode != null) 'calling_code': callingCode,
      if (flag != null) 'flag': flag,
      if (emojiFlag != null) 'emoji_flag': emojiFlag,
      if (emojiUnicode != null) 'emoji_unicode': emojiUnicode,
      if (languages != null) 'languages': languages,
      if (currency != null) 'currency': currency,
      if (timeZone != null) 'time_zone': timeZone,
      if (residence != null) 'residence': residence,
      if (accuracyRadius != null) 'accuracy_radius': accuracyRadius,
    };
  }
}

/// IP Geolocation Service
class IPGeolocationService {
  static final Logger _logger = Logger();
  static Dio? _dio;
  static const String _apiKey =
      'eca677b284b3bac29eb72f5e496aa9047f26543605efe99ff2ce35c9';
  static const String _baseUrl = 'https://api.ipdata.co';

  static Dio get _dioInstance {
    _dio ??= Dio(
      BaseOptions(
        baseUrl: _baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'accept': '*/*',
          'accept-language': 'en-US,en;q=0.9',
          'user-agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
        },
      ),
    );
    return _dio!;
  }

  /// Fetch IP geolocation data using Dio
  static Future<IPGeolocationData?> fetchLocationDataWithDio() async {
    try {
      final response = await _dioInstance.get(
        '/',
        queryParameters: {'api-key': _apiKey},
        options: Options(
          headers: {'cache-control': 'no-cache', 'pragma': 'no-cache'},
        ),
      );

      _logger.i('Dio Response Status: ${response.statusCode}');
      _logger.d('Dio Response Data: ${response.data}');

      if (response.statusCode == 200 && response.data != null) {
        // Handle both Map and String responses
        Map<String, dynamic> jsonData;
        if (response.data is Map) {
          jsonData = response.data as Map<String, dynamic>;
        } else if (response.data is String) {
          // If response is a string, try to parse it
          try {
            jsonData =
                json.decode(response.data as String) as Map<String, dynamic>;
          } catch (e) {
            _logger.e('Dio: Failed to parse response data: $e');
            return null;
          }
        } else {
          _logger.w(
            'Dio: Unexpected response data type: ${response.data.runtimeType}',
          );
          return null;
        }

        try {
          final data = IPGeolocationData.fromJson(jsonData);
          _logger.i(
            'Dio: IP geolocation data fetched successfully: ${data.countryName ?? data.countryCode ?? "Unknown"}',
          );
          return data;
        } catch (e) {
          _logger.e('Dio: Error parsing IP geolocation data: $e');
          _logger.d('Dio: Response data: $jsonData');
          return null;
        }
      }

      _logger.w('Dio: Failed to fetch IP geolocation: ${response.statusCode}');
      return null;
    } on DioException catch (e) {
      _logger.e('Dio error fetching IP geolocation: ${e.message}');
      if (e.response != null) {
        _logger.e('Dio Response status: ${e.response?.statusCode}');
        _logger.e('Dio Response data: ${e.response?.data}');
      }
      return null;
    } catch (e, stackTrace) {
      _logger.e('Dio: Error fetching IP geolocation: $e');
      _logger.e('Dio: Stack trace: $stackTrace');
      return null;
    }
  }

  /// Fetch IP geolocation data using HTTP package
  static Future<IPGeolocationData?> fetchLocationDataWithHttp() async {
    try {
      final uri = Uri.parse('$_baseUrl/?api-key=$_apiKey');

      _logger.i('HTTP: Fetching location data from: $uri');

      final response = await http
          .get(
            uri,
            headers: {
              'accept': '*/*',
              'accept-language': 'en-US,en;q=0.9',
              'cache-control': 'no-cache',
              'pragma': 'no-cache',
              'user-agent':
                  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
            },
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              _logger.e('HTTP: Request timeout');
              throw TimeoutException('Request timeout after 10 seconds');
            },
          );

      _logger.i('HTTP Response Status: ${response.statusCode}');
      _logger.d('HTTP Response Body: ${response.body}');

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        try {
          final jsonData = json.decode(response.body) as Map<String, dynamic>;

          try {
            final data = IPGeolocationData.fromJson(jsonData);
            _logger.i(
              'HTTP: IP geolocation data fetched successfully: ${data.countryName ?? data.countryCode ?? "Unknown"}',
            );
            return data;
          } catch (e) {
            _logger.e('HTTP: Error parsing IP geolocation data: $e');
            _logger.d('HTTP: Response data: $jsonData');
            return null;
          }
        } catch (e) {
          _logger.e('HTTP: Failed to parse JSON: $e');
          _logger.d('HTTP: Response body: ${response.body}');
          return null;
        }
      }

      _logger.w('HTTP: Failed to fetch IP geolocation: ${response.statusCode}');
      _logger.w('HTTP: Response body: ${response.body}');
      return null;
    } on TimeoutException catch (e) {
      _logger.e('HTTP: Timeout error: $e');
      return null;
    } on http.ClientException catch (e) {
      _logger.e('HTTP: Client error: $e');
      return null;
    } catch (e, stackTrace) {
      _logger.e('HTTP: Error fetching IP geolocation: $e');
      _logger.e('HTTP: Stack trace: $stackTrace');
      return null;
    }
  }

  /// Fetch IP geolocation data from server API with optional GPS coordinates
  static Future<IPGeolocationData?> fetchLocationDataFromServer({
    double? latitude,
    double? longitude,
  }) async {
    try {
      _logger.i('Fetching location data from server API...');

      final apiBaseUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:3000';

      // Build URL with GPS coordinates if provided
      final baseUrl = '$apiBaseUrl/api/geolocation/location';
      final uri = latitude != null && longitude != null
          ? Uri.parse(baseUrl).replace(
              queryParameters: {
                'latitude': latitude.toString(),
                'longitude': longitude.toString(),
              },
            )
          : Uri.parse(baseUrl);

      _logger.d('API URL: $uri');
      if (latitude != null && longitude != null) {
        _logger.i('Including GPS coordinates: lat=$latitude, lon=$longitude');
      }

      final response = await http
          .get(
            uri,
            headers: {
              'accept': 'application/json',
              'content-type': 'application/json',
            },
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              _logger.e('Server API: Request timeout');
              throw TimeoutException('Request timeout after 10 seconds');
            },
          );

      _logger.i('Server API Response Status: ${response.statusCode}');
      _logger.d('Server API Response Body: ${response.body}');

      if (response.statusCode == 200 && response.body.isNotEmpty) {
        try {
          final jsonResponse =
              json.decode(response.body) as Map<String, dynamic>;

          if (jsonResponse['success'] == true && jsonResponse['data'] != null) {
            final jsonData = jsonResponse['data'] as Map<String, dynamic>;

            try {
              final data = IPGeolocationData.fromJson(jsonData);
              _logger.i(
                'Server API: IP geolocation data fetched successfully: ${data.countryName ?? data.countryCode ?? "Unknown"}',
              );
              return data;
            } catch (e) {
              _logger.e('Server API: Error parsing IP geolocation data: $e');
              _logger.d('Server API: Response data: $jsonData');
              return null;
            }
          } else {
            _logger.w('Server API: Response indicates failure: $jsonResponse');
            return null;
          }
        } catch (e) {
          _logger.e('Server API: Failed to parse JSON: $e');
          _logger.d('Server API: Response body: ${response.body}');
          return null;
        }
      }

      _logger.w(
        'Server API: Failed to fetch IP geolocation: ${response.statusCode}',
      );
      _logger.w('Server API: Response body: ${response.body}');
      return null;
    } on TimeoutException catch (e) {
      _logger.e('Server API: Timeout error: $e');
      return null;
    } on http.ClientException catch (e) {
      _logger.e('Server API: Client error: $e');
      _logger.w('Falling back to direct HTTP method...');
      // Fallback to direct HTTP if server is unavailable
      return await fetchLocationDataWithHttp();
    } catch (e, stackTrace) {
      _logger.e('Server API: Error fetching IP geolocation: $e');
      _logger.e('Server API: Stack trace: $stackTrace');
      _logger.w('Falling back to direct HTTP method...');
      // Fallback to direct HTTP if server is unavailable
      return await fetchLocationDataWithHttp();
    }
  }

  /// Fetch IP geolocation data from server API (backward compatibility)
  static Future<IPGeolocationData?> fetchLocationData() async {
    return await fetchLocationDataFromServer();
  }
}
