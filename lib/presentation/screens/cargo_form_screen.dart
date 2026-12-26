import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/models/cargo.dart';
import '../../domain/rules/validators.dart';
import '../../state/auth_provider.dart';
import '../../state/user_provider.dart';

class CargoFormScreen extends StatefulWidget {
  const CargoFormScreen({super.key, this.cargo});
  final Cargo? cargo;
  @override
  State<CargoFormScreen> createState() => _CargoFormScreenState();
}

class _CargoFormScreenState extends State<CargoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _trackCode = TextEditingController(text: widget.cargo?.trackCode);
  late final _description = TextEditingController(text: widget.cargo?.description);
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _trackCode.dispose();
    _description.dispose();
    super.dispose();
  }
  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final provider = context.read<UserProvider>();
    final userId = context.read<AuthProvider>().user!.id;
    final cargo = widget.cargo;
    final error = cargo == null
        ? await provider.add(userId, _trackCode.text, _description.text)
        : await provider.update(cargo, _trackCode.text, _description.text);
    if (!mounted) return;
    if (error == null) return context.pop();
    setState(() {
      _isSaving = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.cargo == null ? 'Ачаа нэмэх' : 'Ачаа засах')),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(24), children: [
          TextFormField(
            controller: _trackCode, validator: validateTrackCode,
            textCapitalization: TextCapitalization.characters,
            decoration: const InputDecoration(labelText: 'Трак код', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _description, validator: validateDescription,
            decoration: const InputDecoration(labelText: 'Барааны тайлбар', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          if (_error != null)
            Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          const SizedBox(height: 8),
          FilledButton(onPressed: _isSaving ? null : _submit, child: const Text('Хадгалах')),
        ]),
      ),
    );
  }
}
