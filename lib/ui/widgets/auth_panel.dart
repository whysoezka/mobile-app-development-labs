import 'package:material_ui/material_ui.dart';
import 'package:my_project/domain/models.dart';
import 'package:my_project/domain/validation.dart';
import 'package:my_project/ui/widgets/app_button.dart';
import 'package:my_project/ui/widgets/app_field.dart';
import 'package:my_project/ui/widgets/notice.dart';
import 'package:my_project/ui/widgets/page_body.dart';

typedef Submit = Future<void> Function(String name, String email, String pass);

class AuthPanel extends StatefulWidget {
  const AuthPanel({
    required this.submit,
    required this.switchPage,
    this.registration = false,
    super.key,
  });
  final Submit submit;
  final Future<String?> Function() switchPage;
  final bool registration;

  @override
  State<AuthPanel> createState() => _AuthPanelState();
}

class _AuthPanelState extends State<AuthPanel> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _mail = TextEditingController();
  final _pass = TextEditingController();
  bool _busy = false;
  String? _error;
  String? _info;

  @override
  void dispose() {
    _name.dispose();
    _mail.dispose();
    _pass.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _info = null;
      _error = null;
    });
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      await widget.submit(_name.text, _mail.text, _pass.text);
      if (mounted) _pass.clear();
    } on OfflineError catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      FocusScope.of(context).unfocus();
      await showDialog<void>(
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
    } on UserError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Помилка локального сховища.');
    } finally {
      if (mounted && _busy) setState(() => _busy = false);
    }
  }

  Future<void> _switch() async {
    final address = await widget.switchPage();
    if (!mounted || address == null) return;
    _mail.text = address;
    _pass.clear();
    setState(() {
      _info = 'Обліковий запис створено. Введіть пароль.';
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final signUp = widget.registration;
    final text = Theme.of(context).textTheme;
    return PageBody(
      child: Form(
        key: _key,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('RoomSense', style: text.titleLarge),
            const SizedBox(height: 18),
            Text(signUp ? 'Реєстрація' : 'Вхід', style: text.headlineMedium),
            const SizedBox(height: 22),
            if (_info != null) Notice(_info!, success: true),
            if (signUp)
              AppField(
                label: 'Ім’я',
                controller: _name,
                validator: Validation.name,
                icon: Icons.person_outline,
              ),
            AppField(
              label: 'Електронна пошта',
              controller: _mail,
              validator: Validation.email,
              icon: Icons.mail_outline,
              keyboard: TextInputType.emailAddress,
            ),
            AppField(
              label: 'Пароль',
              controller: _pass,
              secret: true,
              validator: Validation.password,
              icon: Icons.lock_outline,
            ),
            if (_error != null) Notice(_error!),
            if (_busy)
              const Center(child: CircularProgressIndicator())
            else ...[
              AppButton(
                label: signUp ? 'Зареєструватися' : 'Увійти',
                onPressed: _submit,
              ),
              TextButton(
                onPressed: _switch,
                child: Text(
                  signUp ? 'Вже маю акаунт' : 'Створити обліковий запис',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
