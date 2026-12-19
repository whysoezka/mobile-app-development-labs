import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/validation.dart';
import 'package:my_project/logic/auth_cubit.dart';
import 'package:my_project/logic/form_cubit.dart';
import 'package:my_project/ui/widgets/app_button.dart';
import 'package:my_project/ui/widgets/app_field.dart';
import 'package:my_project/ui/widgets/brand_title.dart';
import 'package:my_project/ui/widgets/notice.dart';
import 'package:my_project/ui/widgets/page_body.dart';

class AuthPanel extends StatelessWidget {
  const AuthPanel({
    required this.switchPage,
    this.registration = false,
    super.key,
  });
  final Future<String?> Function() switchPage;
  final bool registration;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        AccountFormCubit(context.read<AuthCubit>(), registration: registration),
    child: BlocConsumer<AccountFormCubit, FormStatus>(
      listener: (context, state) {
        final e = state.error;
        if (e is! OfflineError) return;
        FocusScope.of(context).unfocus();
        showDialog<void>(
          context: context,
          builder: (dialog) => AlertDialog(
            title: const Text('Вхід недоступний'),
            content: Text(e.message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialog).pop(),
                child: const Text('Зрозуміло'),
              ),
            ],
          ),
        );
      },
      builder: (context, state) {
        final form = context.read<AccountFormCubit>();
        final signUp = registration;
        final text = Theme.of(context).textTheme;
        Future<void> switchScreen() async {
          final email = await switchPage();
          if (context.mounted && email != null) form.registered(email);
        }

        return PopScope(
          canPop: !state.busy,
          child: PageBody(
            child: Form(
              key: ObjectKey(state.createdEmail == null ? form : state),
              child: Builder(
                builder: (context) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BrandTitle(style: text.titleLarge),
                    const SizedBox(height: 18),
                    Text(
                      signUp ? 'Реєстрація' : 'Вхід',
                      style: text.headlineMedium,
                    ),
                    const SizedBox(height: 22),
                    if (state.createdEmail != null)
                      const Notice(
                        'Обліковий запис створено. Введіть пароль.',
                        success: true,
                      ),
                    if (signUp)
                      AppField(
                        label: 'Ім’я',
                        value: form.name,
                        onChanged: (v) => form.name = v,
                        validator: Validation.name,
                        icon: Icons.person_outline,
                      ),
                    AppField(
                      label: 'Електронна пошта',
                      value: form.email,
                      onChanged: (v) => form.email = v,
                      validator: Validation.email,
                      icon: Icons.mail_outline,
                      keyboard: TextInputType.emailAddress,
                    ),
                    AppField(
                      label: 'Пароль',
                      value: form.password,
                      onChanged: (v) => form.password = v,
                      secret: true,
                      validator: Validation.password,
                      icon: Icons.lock_outline,
                    ),
                    if (state.error != null && state.error is! OfflineError)
                      Notice(state.error!.message),
                    if (state.busy)
                      const Center(child: CircularProgressIndicator())
                    else ...[
                      AppButton(
                        label: signUp ? 'Зареєструватися' : 'Увійти',
                        onPressed: () async {
                          if (!Form.of(context).validate()) return;
                          final ok = await form.submit();
                          if (ok && signUp && context.mounted) {
                            Navigator.of(context).pop(form.email.trim());
                          }
                        },
                      ),
                      TextButton(
                        onPressed: switchScreen,
                        child: Text(
                          signUp
                              ? 'Вже маю акаунт'
                              : 'Створити обліковий запис',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
