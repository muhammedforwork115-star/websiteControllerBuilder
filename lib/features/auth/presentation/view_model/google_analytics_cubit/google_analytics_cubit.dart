import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:website_controller/core/services/google_analytics_services.dart';

import 'google_analytics_state.dart';

class GoogleAnalyticsCubit extends Cubit<GoogleAnalyticsState> {
  GoogleAnalyticsCubit(this._service) : super(const GoogleAnalyticsInitial());

  final GoogleAnalyticsService _service;

  int _requestId = 0;

  // Start analytics after authentication.
  Future<void> startAnalytics() async {
    if (state is GoogleAnalyticsLoaded || state is GoogleAnalyticsLoading) {
      return;
    }

    await _fetchAnalytics();
  }

  // Refresh analytics data.
  Future<void> forceRefresh() => _fetchAnalytics();

  Future<void> _fetchAnalytics() async {
    final requestId = ++_requestId;

    emit(const GoogleAnalyticsLoading());

    try {
      final data = await _service.fetchAnalytics(allowInteractiveSignIn: true);

      if (isClosed || requestId != _requestId) return;

      emit(
        GoogleAnalyticsLoaded(
          totalVisitors: data.totalVisitors,
          realtimeVisitors: data.realtimeVisitors,
        ),
      );
    } catch (error) {
      if (isClosed || requestId != _requestId) return;

      emit(GoogleAnalyticsError(message: _userFriendlyError(error)));
    }
  }

  String _userFriendlyError(Object error) {
    final message = error.toString();

    if (message.contains('Google authentication required')) {
      return 'Google sign-in was cancelled. Please try again.';
    }

    if (message.contains('SERVICE_DISABLED')) {
      return 'Google Analytics Data API is disabled. '
          'Enable it in Google Cloud and try again.';
    }

    if (message.contains('401')) {
      return 'Google Analytics authorization expired. '
          'Please sign in again.';
    }

    if (message.contains('403')) {
      return 'Your Google account does not have permission.';
    }

    if (message.contains('404')) {
      return 'Google Analytics property was not found.';
    }

    if (message.contains('429')) {
      return 'Too many requests.';
    }

    return message;
  }

  @override
  Future<void> close() {
    _requestId++;
    return super.close();
  }
}
