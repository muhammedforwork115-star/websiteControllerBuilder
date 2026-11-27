import 'package:material_ui/material_ui.dart';
import 'package:website_controller/core/text_styles.dart';
import 'package:website_controller/features/auth/presentation/view/widgets/custom_circle_avatar.dart';
import 'package:website_controller/features/auth/presentation/view/widgets/signin_button.dart';

class SigninCard extends StatelessWidget {
  const SigninCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(28),
          decoration: containerDecoration(colorScheme),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomCircleAvatar(colorScheme: colorScheme),

              const SizedBox(height: 22),

              Text(
                'Connect website analytics',
                textAlign: TextAlign.center,
                style: TextStyles.extraBold23Ink(context),
              ),

              const SizedBox(height: 10),

              const SizedBox(height: 26),

              SigninButton(colorScheme: colorScheme),
            ],
          ),
        ),
      ),
    );
  }

  BoxDecoration containerDecoration(ColorScheme colorScheme) {
    return BoxDecoration(
      color: colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(24),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withValues(alpha: .3),
          blurRadius: 30,
          offset: const Offset(0, 12),
        ),
      ],
    );
  }
}
