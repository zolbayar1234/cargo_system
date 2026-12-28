import 'package:material_ui/material_ui.dart';

import '../../domain/models/cargo.dart';
import '../../domain/models/user.dart';
import 'status_badge.dart';

class CargoCard extends StatelessWidget {
  const CargoCard({super.key, required this.cargo, required this.onTap, this.owner});
  final Cargo cargo;
  final VoidCallback onTap;
  final User? owner;

  @override
  Widget build(BuildContext context) {
    final price = cargo.price == null ? 'Үнэ бодогдоогүй' : '${cargo.price}₮';
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        title: Text(cargo.trackCode),
        subtitle: Text(owner == null ? price : '${owner!.name} · ${owner!.phone}\n$price'),
        trailing: StatusBadge(status: cargo.status),
      ),
    );
  }
}
