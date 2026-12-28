import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/sqlite/sqlite_cargo_repository.dart';
import 'cargo_card.dart';

class AdminCargoList extends StatelessWidget {
  const AdminCargoList({super.key, required this.items});
  final List<OwnedCargo> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const Center(child: Text('Ачаа олдсонгүй'));
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length,
      itemBuilder: (context, i) => CargoCard(
        cargo: items[i].cargo, owner: items[i].owner,
        onTap: () => context.push('/admin/cargo/${items[i].cargo.id}'),
      ),
    );
  }
}
