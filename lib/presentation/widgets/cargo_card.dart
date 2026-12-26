import 'package:material_ui/material_ui.dart';

import '../../domain/models/cargo.dart';
import 'status_badge.dart';

class CargoCard extends StatelessWidget {
  const CargoCard({super.key, required this.cargo, required this.onTap});
  final Cargo cargo;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        onTap: onTap,
        title: Text(cargo.trackCode),
        subtitle: Text(cargo.price == null ? 'Үнэ бодогдоогүй' : '${cargo.price}₮'),
        trailing: StatusBadge(status: cargo.status),
      ),
    );
  }
}
