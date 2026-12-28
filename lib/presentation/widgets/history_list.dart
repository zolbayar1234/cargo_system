import 'package:material_ui/material_ui.dart';

import '../../domain/models/cargo.dart';

class HistoryList extends StatelessWidget {
  const HistoryList({super.key, required this.history});
  final Future<List<CargoHistory>> history;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<CargoHistory>>(
      future: history,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const Text('Түүхийг уншиж чадсангүй');
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        return Column(children: [
          for (final item in snapshot.data!)
            ListTile(
              dense: true,
              title: Text('•  ${item.status.label}'),
              trailing: Text(item.changedAt.toString().substring(0, 16)),
            ),
        ]);
      },
    );
  }
}
