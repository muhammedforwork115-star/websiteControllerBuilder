sealed class GoogleAnalyticsState {
  const GoogleAnalyticsState();
}

class GoogleAnalyticsInitial extends GoogleAnalyticsState {
  const GoogleAnalyticsInitial();
}

class GoogleAnalyticsLoading extends GoogleAnalyticsState {
  const GoogleAnalyticsLoading();
}

class GoogleAnalyticsLoaded extends GoogleAnalyticsState {
  const GoogleAnalyticsLoaded({
    required this.totalVisitors,
    required this.realtimeVisitors,
  });

  final int totalVisitors;
  final int realtimeVisitors;
}

class GoogleAnalyticsCancelled extends GoogleAnalyticsState {
  const GoogleAnalyticsCancelled();
}

class GoogleAnalyticsError extends GoogleAnalyticsState {
  const GoogleAnalyticsError({required this.message});

  final String message;
}
