import 'package:material_ui/material_ui.dart';

class AsyncStateView extends StatelessWidget {
  const AsyncStateView({
    super.key, required this.isLoading, required this.error, required this.isEmpty,
    required this.emptyText, required this.onRetry, required this.child,
  });
  final bool isLoading;
  final String? error;
  final bool isEmpty;
  final String emptyText;
  final VoidCallback onRetry;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (error != null) {
      return Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(error!),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Дахин оролдох')),
        ]),
      );
    }
    if (isEmpty) return Center(child: Text(emptyText));
    return child;
  }
}
