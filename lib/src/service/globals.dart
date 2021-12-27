import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/service/db_service.dart';

class Globals {
  factory Globals() => _globals;
  Globals._internal();

  User get user => _user;
  void setUser(User u) {
    _user = u;
  }

  DBService get dbService => _dbService;

  bool get isLoading => _isLoading;
  void setLoading(bool l) {
    _isLoading = l;
  }

  static final Globals _globals = Globals._internal();
  User _user = User.empty();
  final DBService _dbService = DBService.getDbService(DBServiceType.supabase);
  bool _isLoading = false;
}
