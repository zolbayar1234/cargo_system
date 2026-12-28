import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'data/firebase/firestore_sync.dart';
import 'data/sqlite/app_database.dart';
import 'data/sqlite/sqlite_auth_repository.dart';
import 'data/sqlite/sqlite_cargo_repository.dart';
Future<void> main() async{
  WidgetsFlutterBinding.ensureInitialized();
  final database = await openAppDatabase();
  final sync = await FirestoreSync.connect();
  runApp(CargoApp(
    authRepository: SqliteAuthRepository(database),
    cargoRepository: SqliteCargoRepository(database),
    sync: sync,
  ));
}