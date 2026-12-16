import 'package:material_ui/material_ui.dart';

import 'counter_controller.dart';

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  final CounterController _controller = CounterController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _decrement() {
    if (!_controller.decrement()) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Значення не може бути від\'ємним')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: scheme.inversePrimary,
        title: const Text('Лічильник із історією'),
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final history = _controller.history;
          return Column(
            children: [
              const SizedBox(height: 24),
              Text(
                '${_controller.value}',
                key: const Key('counter-value'),
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: _controller.isHighlighted
                          ? scheme.tertiary
                          : scheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    onPressed: _controller.increment,
                    icon: const Icon(Icons.add),
                    label: const Text('+'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.tonalIcon(
                    onPressed: _decrement,
                    icon: const Icon(Icons.remove),
                    label: const Text('−'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _controller.reset,
                    icon: const Icon(Icons.restart_alt),
                    label: const Text('Скинути'),
                  ),
                ],
              ),
              const Divider(height: 32),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Останні дії',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              Expanded(
                child: history.isEmpty
                    ? const Center(child: Text('Дій ще не було'))
                    : ListView.builder(
                        itemCount: history.length,
                        itemBuilder: (context, index) {
                          final entry = history[index];
                          return ListTile(
                            dense: true,
                            leading: Text(entry.timeLabel),
                            title: Text(entry.action),
                            trailing: Text('${entry.value}'),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
