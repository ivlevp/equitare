enum EqUser { sofia, pasha, alex, alice, driver }

extension EqUserFriendly on EqUser {
  get name {
    switch (this) {
      case EqUser.driver:
        return 'Driver';
      case EqUser.sofia:
        return 'Соня';
      case EqUser.pasha:
        return 'Паша';
      case EqUser.alex:
        return 'Алёша';
      case EqUser.alice:
        return 'Алиса';
    }
  }
}

enum UserStatus { ok, disabled }
enum UserType { passenger, driver }

class User {
  User(
      {this.type = UserType.passenger,
      required this.id,
      required this.status,
      required this.name,
      required this.created,
      required this.updated});

  factory User.fromJson(Map<dynamic, dynamic> map) => User(
      id: map[_idCol],
      type: UserType.values[map[_typeCol]],
      name: map[_nameCol],
      status: UserStatus.values[map[_statusCol]],
      created: DateTime.fromMicrosecondsSinceEpoch(map[_createdCol]),
      updated: DateTime.fromMicrosecondsSinceEpoch(map[_updatedCol]));

  Map toJson() => {
        _idCol: id,
        _typeCol: type.index,
        _nameCol: name,
        _statusCol: status.index,
        _createdCol: created.millisecondsSinceEpoch,
        _updatedCol: updated.millisecondsSinceEpoch,
      };

  bool get isDriver => type == UserType.driver;
  bool get isPassenger => type == UserType.passenger;

  int id;
  UserType type = UserType.passenger;
  UserStatus status = UserStatus.ok;
  String name;
  DateTime created = DateTime.now();
  DateTime updated = DateTime.now();

  static const _idCol = 'eqId';
  static const _typeCol = 'eqType';
  static const _statusCol = 'eqStatus';
  static const _nameCol = 'eqName';
  static const _createdCol = 'eqCreated';
  static const _updatedCol = 'eqUpdated';
}
