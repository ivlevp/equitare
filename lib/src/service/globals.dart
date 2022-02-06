import 'package:equitare/src/models/user.dart';
import 'package:equitare/src/models/user_ride.dart';
import 'package:equitare/src/service/db_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
  UserRide? userRide;

  void showError(String msg) {
    if (!Get.isSnackbarOpen) {
      Get.snackbar('Error'.tr, msg,
          icon: const Icon(Icons.error_outline, color: Colors.redAccent),
          snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<User> getUser(int userId) async {
    User? u = _users[userId];
    if (u != null) return u;
    u = await _dbService.getUser(userId);
    if (_users.length > 1000) _users.clear();
    _users[userId] = u;
    return u;
  }

  bool isPassengerHasDriver() {
    if (userRide == null) return false;
    return userRide!.userId != user.id;
  }

  final Map<int, User> _users = {};
}
