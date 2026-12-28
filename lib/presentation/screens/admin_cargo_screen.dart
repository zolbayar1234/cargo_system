import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../app/theme.dart';
import '../../domain/models/cargo.dart';
import '../../domain/rules/cargo_rules.dart';
import '../../domain/rules/validators.dart';
import '../../state/admin_provider.dart';
import '../../state/auth_provider.dart';
import '../widgets/history_list.dart';
import '../widgets/status_badge.dart';

class AdminCargoScreen extends StatefulWidget {
  const AdminCargoScreen({super.key, required this.cargoId});
  final String cargoId;
  @override
  State<AdminCargoScreen> createState() => _AdminCargoScreenState();
}

class _AdminCargoScreenState extends State<AdminCargoScreen> {
  final _formKey = GlobalKey<FormState>();
  late final AdminProvider _provider = context.read<AdminProvider>();
  late final _weight = TextEditingController(
    text: _provider.findById(widget.cargoId)?.cargo.weight?.toString(),
  );
  late Future<List<CargoHistory>> _history = _provider.getHistory(widget.cargoId);
  bool _isSaving = false;

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }
  Future<void> _save(Future<String?> Function() action, String success) async {
    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);
    final error = await action();
    if (!mounted) return;
    setState(() {
      _isSaving = false;
      _history = _provider.getHistory(widget.cargoId);
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error ?? success)));
  }
  void _saveWeight() {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AuthProvider>().user!;
    final weight = parseWeight(_weight.text)!;
    _save(() => _provider.setWeight(user, widget.cargoId, weight), 'Жин хадгалагдлаа');
  }
  void _changeStatus(CargoStatus next) {
    final cargo = _provider.findById(widget.cargoId)!.cargo;
    if (cargo.status == CargoStatus.atWarehouse && parseWeight(_weight.text) != cargo.weight) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Эхлээд жингээ хадгална уу')));
      return;
    }
    final user = context.read<AuthProvider>().user!;
    _save(() => _provider.changeStatus(user, widget.cargoId, next), 'Төлөв: ${next.label}');
  }

  @override
  Widget build(BuildContext context) {
    final item = context.watch<AdminProvider>().findById(widget.cargoId);
    if (item == null) {
      return Scaffold(appBar: AppBar(), body: const Center(child: Text('Ачаа олдсонгүй')));
    }
    final cargo = item.cargo;
    final next = cargo.status.next;
    return Scaffold(
      appBar: AppBar(title: Text(cargo.trackCode)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Align(alignment: Alignment.centerLeft, child: StatusBadge(status: cargo.status)),
        ListTile(title: const Text('Эзэн'), subtitle: Text('${item.owner.name} · ${item.owner.phone}')),
        ListTile(title: const Text('Тайлбар'), subtitle: Text(cargo.description)),
        if (cargo.status == CargoStatus.atWarehouse)
          _weightForm()
        else ...[
          ListTile(title: const Text('Жин'), subtitle: Text(cargo.weight == null ? 'Жинлээгүй' : '${cargo.weight} кг')),
          ListTile(title: const Text('Үнэ'), subtitle: Text(cargo.price == null ? 'Үнэ бодогдоогүй' : '${cargo.price}₮')),
        ],
        if (next != null)
          FilledButton(
            onPressed: _isSaving ? null : () => _changeStatus(next),
            child: Text('«${next.label}» болгох'),
          ),
        const Divider(height: 32),
        Text('Төлөвийн түүх', style: Theme.of(context).textTheme.titleMedium),
        HistoryList(history: _history),
      ]),
    );
  }
  Widget _weightForm() {
    final weight = parseWeight(_weight.text);
    final isValid = weight != null && CargoRules.isValidWeight(weight);
    return Form(
      key: _formKey,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        TextFormField(
          controller: _weight, validator: validateWeight, onChanged: (_) => setState(() {}),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Жин (кг)', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        Container(
          color: AppColors.lightBlue,
          child: ListTile(
            title: const Text('Үнэ (1 кг = ${CargoRules.tariff}₮)'),
            trailing: Text(
              isValid ? '${CargoRules.calculatePrice(weight)}₮' : '-',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: _isSaving ? null : _saveWeight, child: const Text('Жин хадгалах')),
        const SizedBox(height: 8),
      ]),
    );
  }
}
