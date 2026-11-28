import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/splash_screen/presentation/view/widgets/bloc_provider_splash_screen_body.dart';

class SplashScreen extends StatelessWidget {
  const new({super.key});
  static const String routeName = "SplashScreen";
  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: BlocProviderSplashScreenBody());
  }
}
