import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/rules/validators.dart';
import '../../state/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }
  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthProvider>().login(_phone.text, _password.text);
  }
  void _goToRegister() {
    context.read<AuthProvider>().clearError();
    context.go('/register');
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Нэвтрэх')),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(24), children: [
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
            child: Text(auth.isLoading ? 'Түр хүлээнэ үү...' : 'Нэвтрэх'),
          ),
          TextButton(
            onPressed: auth.isLoading ? null : _goToRegister,
            child: const Text('Шинээр бүртгүүлэх'),
          ),
        ]),
      ),
    );
  }
}
