import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../domain/rules/cargo_rules.dart';
import '../../state/admin_provider.dart';
import '../../state/auth_provider.dart';
import '../widgets/admin_cargo_list.dart';
import '../widgets/async_state_view.dart';
import '../widgets/search_field.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});
  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }
  void _load() {
    if (!mounted) return;
    final user = context.read<AuthProvider>().user;
    if (user != null) context.read<AdminProvider>().load(user);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Админ'), actions: [
        IconButton(
          tooltip: 'Гарах', icon: const Icon(Icons.logout),
          onPressed: () => context.read<AuthProvider>().logout(),
        ),
      ]),
      body: Column(children: [
        SearchField(onChanged: (value) => setState(() => _query = value)),
        Expanded(
          child: AsyncStateView(
            isLoading: provider.isLoading, error: provider.error, isEmpty: provider.total == 0,
            emptyText: 'Бүртгэлтэй ачаа алга', onRetry: _load,
            child: _query.trim().isEmpty
                ? _StatusList(provider: provider)
                : AdminCargoList(items: provider.search(_query)),
          ),
        ),
      ]),
    );
  }
}

class _StatusList extends StatelessWidget {
  const _StatusList({required this.provider});
  final AdminProvider provider;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium;
    return ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [
      Card(
        color: AppColors.lightBlue, margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(title: const Text('Бүх ачаа'), trailing: Text('${provider.total}', style: style)),
      ),
      for (final status in CargoStatus.values)
        Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            title: Text(status.label),
            trailing: Text('${provider.countOf(status)}  ›', style: style),
            onTap: () => context.go('/admin/status/${status.name}'),
          ),
        ),
    ]);
  }
}
