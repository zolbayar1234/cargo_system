import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../domain/rules/cargo_rules.dart';

class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final CargoStatus status;

  @override
  Widget build(BuildContext context) {
    final isDelivered = status == CargoStatus.delivered;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isDelivered ? AppColors.blue : AppColors.lightBlue,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 12,
          color: isDelivered ? Colors.white : AppColors.darkBlue,
        ),
      ),
    );
  }
}
