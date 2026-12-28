import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/rules/cargo_rules.dart';
import '../../state/admin_provider.dart';
import '../../state/auth_provider.dart';
import '../widgets/admin_cargo_list.dart';
import '../widgets/async_state_view.dart';
import '../widgets/search_field.dart';

class AdminStatusScreen extends StatefulWidget {
  const AdminStatusScreen({super.key, required this.status});
  final CargoStatus status;
  @override
  State<AdminStatusScreen> createState() => _AdminStatusScreenState();
}

class _AdminStatusScreenState extends State<AdminStatusScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminProvider>();
    final count = provider.countOf(widget.status);
    return Scaffold(
      appBar: AppBar(title: Text('${widget.status.label} ($count)')),
      body: Column(children: [
        SearchField(onChanged: (value) => setState(() => _query = value)),
        Expanded(
          child: AsyncStateView(
            isLoading: provider.isLoading, error: provider.error, isEmpty: count == 0,
            emptyText: 'Энэ төлөвт ачаа алга',
            onRetry: () => provider.load(context.read<AuthProvider>().user!),
            child: AdminCargoList(items: provider.search(_query, status: widget.status)),
          ),
        ),
      ]),
    );
  }
}
