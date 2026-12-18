import 'package:material_ui/material_ui.dart';
import 'package:my_project/widgets/app_button.dart';
import 'package:my_project/widgets/app_field.dart';
import 'package:my_project/widgets/page_body.dart';

class AuthPanel extends StatelessWidget {
  const AuthPanel({
    required this.title,
    required this.primary,
    required this.secondary,
    required this.onSubmit,
    required this.onSwitch,
    this.showName = false,
    super.key,
  });

  final String title;
  final String primary;
  final String secondary;
  final VoidCallback onSubmit;
  final VoidCallback onSwitch;
  final bool showName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                child: const Icon(Icons.sensors_rounded),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text('RoomSense', style: theme.textTheme.titleLarge),
              ),
            ],
          ),
          const SizedBox(height: 26),
          Text(title, style: theme.textTheme.headlineMedium),
          const SizedBox(height: 6),
          const Text('Температура й вологість у кожній кімнаті.'),
          const SizedBox(height: 24),
          if (showName)
            const AppField(label: 'Ім’я', icon: Icons.person_outline),
          const AppField(
            label: 'Електронна пошта',
            icon: Icons.mail_outline,
            inputType: TextInputType.emailAddress,
          ),
          const AppField(
            label: 'Пароль',
            icon: Icons.lock_outline,
            secret: true,
          ),
          const SizedBox(height: 6),
          AppButton(label: primary, onPressed: onSubmit),
          TextButton(onPressed: onSwitch, child: Text(secondary)),
          Text(
            'Демо. Можна продовжити без заповнення полів.',
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
