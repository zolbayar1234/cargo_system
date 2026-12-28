import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/firebase/firestore_sync.dart';
import '../data/session_storage.dart';
import '../data/sqlite/sqlite_auth_repository.dart';
import '../data/sqlite/sqlite_cargo_repository.dart';
import '../state/admin_provider.dart';
import '../state/auth_provider.dart';
import '../state/user_provider.dart';
import 'router.dart';
import 'theme.dart';

class CargoApp extends StatefulWidget {
  const CargoApp({super.key, required this.authRepository, required this.cargoRepository, this.sync});

  final SqliteAuthRepository authRepository;
  final SqliteCargoRepository cargoRepository;
  final FirestoreSync? sync;

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  late final AuthProvider _auth = AuthProvider(
    widget.authRepository,
    SessionStorage(),
    widget.sync,
  )..restore();
  late final GoRouter _router = createRouter(_auth);
  @override
  void dispose() {
    _router.dispose();
    _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _auth),
        ChangeNotifierProvider(create: (_) => UserProvider(widget.cargoRepository, widget.sync)),
        ChangeNotifierProvider(create: (_) => AdminProvider(widget.cargoRepository, widget.sync)),
      ],
      child: MaterialApp.router(
        title: 'Карго',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        routerConfig: _router,
      ),
    );
  }
}