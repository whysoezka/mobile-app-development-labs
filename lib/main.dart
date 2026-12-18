import 'package:material_ui/material_ui.dart';

void main() => runApp(const CounterApp());

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Лічильник',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00695C)),
        useMaterial3: true,
      ),
      home: const CounterScreen(),
    );
  }
}

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  static const String _reset = 'Avada Kedavra';
  static final RegExp _integer = RegExp(r'^[+-]?[0-9]+$');
  final TextEditingController _input = TextEditingController();
  int _count = 0;
  String? _error;
  String _status = 'Введіть ціле число, наприклад 7 або -2.';

  void _apply() {
    final text = _input.text;
    if (text == _reset) {
      _save(0, '$_reset — лічильник обнулено.');
      return;
    }

    final delta = _integer.hasMatch(text)
        ? int.tryParse(text, radix: 10)
        : null;
    if (delta == null) {
      setState(() {
        _error = 'Введіть ціле число або точну команду $_reset.';
      });
      return;
    }

    final next = _count + delta;
    if ((delta > 0 && next < _count) || (delta < 0 && next > _count)) {
      setState(() {
        _error = 'Сума за межами діапазону int. Введіть менше число.';
      });
      return;
    }
    _save(next, '$_count + ($delta) = $next');
  }

  void _save(int value, String message) {
    setState(() {
      _count = value;
      _error = null;
      _status = message;
    });
    _input.clear();
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Лічильник')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Поточне значення', textAlign: TextAlign.center),
                  const SizedBox(height: 8),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$_count',
                      key: const Key('count'),
                      style: theme.textTheme.displayLarge?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(_status, textAlign: TextAlign.center),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _input,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _apply(),
                    decoration: InputDecoration(
                      labelText: 'Число або команда',
                      helperText: 'Для скидання введіть $_reset',
                      helperMaxLines: 3,
                      errorText: _error,
                      errorMaxLines: 4,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _apply,
                    child: const Text('Застосувати'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
