import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../state/auth_provider.dart';
import '../../state/user_provider.dart';
import '../widgets/async_state_view.dart';
import '../widgets/cargo_card.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  void _load() {
    if (!mounted) return;
    final user = context.read<AuthProvider>().user;
    if (user != null) context.read<UserProvider>().load(user.id);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UserProvider>();
    final cargos = provider.cargos;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Миний ачаа'),
        actions: [
          IconButton(
            tooltip: 'Ачаа нэмэх',
            icon: const Icon(Icons.add),
            onPressed: () => context.go('/home/new'),
          ),
          IconButton(
            tooltip: 'Гарах',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: AsyncStateView(
        isLoading: provider.isLoading,
        error: provider.error,
        isEmpty: cargos.isEmpty,
        emptyText: 'Ачаа алга. + товчоор нэмнэ үү',
        onRetry: _load,
        child: ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: cargos.length,
          itemBuilder: (context, i) => CargoCard(
            cargo: cargos[i],
            onTap: () => context.go('/home/cargo/${cargos[i].id}'),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: AppColors.lightBlue,
        child: SafeArea(
          child: ListTile(
            title: const Text('Нийт төлбөр'),
            trailing: Text(
              '${provider.totalUnpaid}₮',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
      ),
    );
  }
}
