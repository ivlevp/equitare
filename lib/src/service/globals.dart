import 'package:equitare/src/models/user.dart';

class Globals {
  factory Globals() => _globals;
  Globals._internal();

  User get user => _user;
  void setUser(User u) {
    _user = u;
  }

  bool get isLoading => _isLoading;
  void setLoading(bool l) {
    _isLoading = l;
  }

  static final Globals _globals = Globals._internal();
  User _user = User.empty();
  bool _isLoading = false;
}
