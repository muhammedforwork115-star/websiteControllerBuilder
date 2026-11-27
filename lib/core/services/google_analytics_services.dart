import 'package:dio/dio.dart';
import 'package:website_controller/features/auth/data/services/google_auth_services.dart';

class GoogleAnalyticsService {
  GoogleAnalyticsService({required this._authService, Dio? dio})
    : _dio = dio ?? Dio();

  final GoogleAuthService _authService;
  final Dio _dio;

  static const propertyId = '545168093';

  // Fetch analytics data once.
  Future<({int totalVisitors, int realtimeVisitors})> fetchAnalytics({
    
    bool allowInteractiveSignIn = false,
  }) async {
    try {
      final token = await _authService.getAccessToken(
        allowInteractiveSignIn: allowInteractiveSignIn,
      );

      if (token == null) {
        throw Exception('Google authentication required.');
      }

      final results = await Future.wait([
        _getTotalVisitors(accessToken: token  ),
        _getRealtimeVisitors(accessToken: token),
      ]);

      return (totalVisitors: results[0], realtimeVisitors: results[1]);
    } on DioException catch (error) {
      throw Exception(
        'Analytics API error: ${error.response?.statusCode}\n'
        '${error.response?.data}',
      );
    } catch (error) {
      throw Exception('Google Analytics error: $error');
    }
  }

  // Total visitors from the beginning of the week.
  Future<int> _getTotalVisitors({
    required String accessToken,
    
  }) async {
    final response = await _dio.post(
      'https://analyticsdata.googleapis.com/v1beta/'
      'properties/$propertyId:runReport',
      options: _headers(accessToken),
      data: {
        'dateRanges': [
          {'startDate': '2020-01-01', 'endDate': 'today'},
        ],
        'metrics': [
          {'name': 'totalUsers'},
        ],
      },
    );

    return _getMetricValue(response.data);
  }

  // Realtime active visitors.
  Future<int> _getRealtimeVisitors({required String accessToken}) async {
    final response = await _dio.post(
      'https://analyticsdata.googleapis.com/v1beta/'
      'properties/$propertyId:runRealtimeReport',
      options: _headers(accessToken),
      data: {
        'metrics': [
          {'name': 'activeUsers'},
        ],
      },
    );

    return _getMetricValue(response.data);
  }

  Options _headers(String token) {
    return Options(
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );
  }

  int _getMetricValue(dynamic data) {
    final rows = data['rows'];

    if (rows == null || rows.isEmpty) return 0;

    final value = rows[0]['metricValues'][0]['value'];

    return int.tryParse(value.toString()) ?? 0;
  }
}
