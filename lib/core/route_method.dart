import 'package:material_ui/material_ui.dart';
import 'package:website_controller/features/controller/presentation/views/category_screen.dart';
import 'package:website_controller/features/controller/presentation/views/create_category_screen.dart';
import 'package:website_controller/features/controller/presentation/views/create_item_screen.dart';
import 'package:website_controller/features/controller/presentation/views/product_screen_details.dart';
import 'package:website_controller/features/controller/presentation/views/update_image_screen.dart';
import 'package:website_controller/core/widgets/controller_scaffold_screen.dart';

import 'package:website_controller/features/splash_screen/presentation/view/splash_screen.dart';
import 'package:website_controller/features/auth/presentation/view/sign_in_screen.dart';

Route<dynamic>? onGenerateRoute(RouteSettings settings) {
  switch (settings.name) {
    case "/":
      return MaterialPageRoute(builder: (context) => const SplashScreen());

    case ControllerScaffoldScreen.routeName:
      return MaterialPageRoute(
        builder: (context) => const ControllerScaffoldScreen(),
      );
    case SplashScreen.routeName:
      return MaterialPageRoute(builder: (context) => const SplashScreen());
    case SigninScreen.routeName:
      return MaterialPageRoute(builder: (context) => const SigninScreen());

    case CategoryScreen.id:
      return MaterialPageRoute(
        settings: settings,
        builder: (context) => const CategoryScreen(),
      );
    case CreateCategoryScreen.id:
      return MaterialPageRoute(
        settings: settings,
        builder: (context) => const CreateCategoryScreen(),
      );
    case WebCreateItemScreen.id:
      return MaterialPageRoute(
        settings: settings,
        builder: (context) => const WebCreateItemScreen(),
      );
    case WebProductScreenDetails.id:
      return MaterialPageRoute(
        settings: settings,
        builder: (context) => const WebProductScreenDetails(),
      );
    case WebUpdateImageScreen.id:
      return MaterialPageRoute(
        settings: settings,
        builder: (context) => const WebUpdateImageScreen(),
      );

    default:
      return MaterialPageRoute(builder: (context) => const SplashScreen());
  }
}
