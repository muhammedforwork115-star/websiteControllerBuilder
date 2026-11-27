
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:website_controller/core/utils/app_text_styles.dart';
// import 'package:website_controller/features/dashboard/presentation/view/widgets/analytics_metrics.dart';
// import 'package:website_controller/features/dashboard/presentation/view/widgets/connection_details.dart';
// import 'package:website_controller/features/dashboard/presentation/view/widgets/status_banner.dart';
// import 'package:website_controller/features/signin/presentation/view_model/google_analytics_cubit/google_analytics_cubit.dart';
// import 'package:website_controller/features/signin/presentation/view_model/google_analytics_cubit/google_analytics_state.dart';

// class DashboardLoadedContent extends StatelessWidget {
//   const new({super.key, required this.state});

//   final GoogleAnalyticsLoaded state;

//   @override
//   Widget build(BuildContext context) {
//     final isCompact = MediaQuery.sizeOf(context).width < 620;
//     return RefreshIndicator(
//       onRefresh: () async {
//         context.read<GoogleAnalyticsCubit>().forceRefresh();
//       },
//       child: ListView(
//         physics: const AlwaysScrollableScrollPhysics(),
//         padding: EdgeInsets.all(isCompact ? 20 : 32),
//         children: [

//           const SizedBox(height: 28),
//           StatusBanner(visitors: state.realtimeVisitors),

//           const SizedBox(height: 20),

//           AnalyticsMetrics(
//             totalVisitors: state.totalVisitors,
//             realtimeVisitors: state.realtimeVisitors,
//             isCompact: isCompact,
//           ),
//           const SizedBox(height: 26),
//           Text('Connection details', style: AppTextStyles.extraBold18(context)),

//           const SizedBox(height: 30),

//           const ConnectionDetails(),

//           const SizedBox(height: 22),

//           Text(
//             'Analytics refresh automatically every 30 seconds. '
//             'Pull down to refresh now.',
//             textAlign: TextAlign.center,
//             style: AppTextStyles.regular13White70(context),
//           ),
//         ],
//       ),
//     );
//   }
// }
