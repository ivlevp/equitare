class Globals {
  factory Globals() => _globals;

  Globals._internal();
  static final Globals _globals = Globals._internal();
  int userId = 0;
}
