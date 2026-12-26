import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/rules/validators.dart';
import '../../state/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }
  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthProvider>().register(_name.text, _phone.text, _password.text);
  }
  void _goToLogin() {
    context.read<AuthProvider>().clearError();
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Бүртгүүлэх')),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(24), children: [
          TextFormField(
            controller: _name, validator: validateName,
            decoration: const InputDecoration(labelText: 'Нэр', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phone, keyboardType: TextInputType.phone, validator: validatePhone,
            decoration: const InputDecoration(labelText: 'Утас', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _password, obscureText: true, validator: validatePassword,
            decoration: const InputDecoration(labelText: 'Нууц үг', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          if (auth.error != null)
            Text(auth.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: auth.isLoading ? null : _submit,
            child: Text(auth.isLoading ? 'Түр хүлээнэ үү...' : 'Бүртгүүлэх'),
          ),
          TextButton(
            onPressed: auth.isLoading ? null : _goToLogin,
            child: const Text('Бүртгэлтэй юу? Нэвтрэх'),
          ),
        ]),
      ),
    );
  }
}
