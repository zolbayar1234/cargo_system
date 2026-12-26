import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/models/cargo.dart';
import '../../state/user_provider.dart';
import '../widgets/status_badge.dart';

class CargoDetailScreen extends StatefulWidget {
  const CargoDetailScreen({super.key, required this.cargoId});

  final String cargoId;

  @override
  State<CargoDetailScreen> createState() => _CargoDetailScreenState();
}

class _CargoDetailScreenState extends State<CargoDetailScreen> {
  late final Future<List<CargoHistory>> _history = context
      .read<UserProvider>()
      .getHistory(widget.cargoId);

  Future<void> _delete(Cargo cargo) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ачаа устгах'),
        content: Text('${cargo.trackCode} ачааг устгах уу?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Болих'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Устгах'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final error = await context.read<UserProvider>().delete(cargo);
    if (!mounted) return;
    if (error == null) {
      context.go('/home');
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cargo = context.watch<UserProvider>().findById(widget.cargoId);
    if (cargo == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Дэлгэрэнгүй')),
        body: const Center(child: Text('Ачаа олдсонгүй')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(cargo.trackCode),
        actions: [
          if (cargo.canEdit) ...[
            IconButton(
              tooltip: 'Засах',
              icon: const Icon(Icons.edit),
              onPressed: () => context.go('/home/cargo/${cargo.id}/edit'),
            ),
            IconButton(
              tooltip: 'Устгах',
              icon: const Icon(Icons.delete),
              onPressed: () => _delete(cargo),
            ),
          ],
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: StatusBadge(status: cargo.status),
          ),
          ListTile(
            title: const Text('Тайлбар'),
            subtitle: Text(cargo.description),
          ),
          ListTile(
            title: const Text('Жин'),
            subtitle: Text(
              cargo.weight == null ? 'Жинлээгүй' : '${cargo.weight} кг',
            ),
          ),
          ListTile(
            title: const Text('Үнэ'),
            subtitle: Text(
              cargo.price == null ? 'Үнэ бодогдоогүй' : '${cargo.price}₮',
            ),
          ),
          const Divider(),
          Text('Төлөвийн түүх', style: Theme.of(context).textTheme.titleMedium),
          FutureBuilder<List<CargoHistory>>(
            future: _history,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Text('Түүхийг уншиж чадсангүй');
              }
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              return Column(
                children: [
                  for (final item in snapshot.data!)
                    ListTile(
                      dense: true,
                      title: Text('•  ${item.status.label}'),
                      trailing: Text(
                        item.changedAt.toString().substring(0, 16),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
