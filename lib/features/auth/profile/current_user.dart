import '../session/auth_session_parser.dart';

class CurrentUserParseException implements Exception {
  const CurrentUserParseException();
}

class CurrentUser {
  const CurrentUser({
    required this.id,
    required this.name,
    required this.email,
    required this.accountStatus,
    required this.role,
    required this.createdAtUtc,
    required this.lastLoginAtUtc,
    required this.customerType,
    required this.phoneNumber,
    required this.preferences,
    required this.specialization,
    required this.bio,
    required this.experienceYears,
    required this.factoryName,
    required this.country,
    required this.city,
    required this.address,
    required this.productionCapacityPerMonth,
  });

  static final RegExp _uuidPattern = RegExp(
    r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
  );
  static final RegExp _dateTimeZonePattern = RegExp(
    r'(?:[zZ]|[+-]\d{2}:\d{2})$',
  );
  static final RegExp _integerStringPattern = RegExp(r'^-?(?:0|[1-9]\d*)$');
  static const int _int32Min = -2147483648;
  static const int _int32Max = 2147483647;

  /// The backend `/auth/me` contract always sends these 18 keys. Nullable
  /// keys must still be present with an explicit `null`; an omitted key is a
  /// malformed profile rather than an unavailable value.
  static const Set<String> _contractKeys = {
    'id',
    'name',
    'email',
    'accountStatus',
    'role',
    'createdAtUtc',
    'lastLoginAtUtc',
    'customerType',
    'phoneNumber',
    'preferences',
    'specialization',
    'bio',
    'experienceYears',
    'factoryName',
    'country',
    'city',
    'address',
    'productionCapacityPerMonth',
  };

  final String id;
  final String name;
  final String email;
  final int accountStatus;
  final int role;
  final DateTime createdAtUtc;
  final DateTime? lastLoginAtUtc;
  final int? customerType;
  final String? phoneNumber;
  final String? preferences;
  final String? specialization;
  final String? bio;
  final int? experienceYears;
  final String? factoryName;
  final String? country;
  final String? city;
  final String? address;
  final int? productionCapacityPerMonth;

  static CurrentUser parse(Object? responseBody) {
    final decoded = AuthSessionParser.decodeJsonObject(responseBody);
    if (decoded is! Map) throw const CurrentUserParseException();

    for (final key in _contractKeys) {
      if (!decoded.containsKey(key)) throw const CurrentUserParseException();
    }

    final id = decoded['id'];
    final name = decoded['name'];
    final email = decoded['email'];

    if (id is! String || !_uuidPattern.hasMatch(id)) {
      throw const CurrentUserParseException();
    }
    if (name is! String || email is! String) {
      throw const CurrentUserParseException();
    }

    final role = decoded['role'];
    final accountStatus = decoded['accountStatus'];
    if (role is! int || accountStatus is! int) {
      throw const CurrentUserParseException();
    }

    return CurrentUser(
      id: id,
      name: name,
      email: email,
      accountStatus: accountStatus,
      role: role,
      createdAtUtc: _parseRequiredDateTime(decoded['createdAtUtc']),
      lastLoginAtUtc: _parseNullableDateTime(decoded['lastLoginAtUtc']),
      customerType: _parseNullableInt(decoded['customerType']),
      phoneNumber: _parseNullableString(decoded['phoneNumber']),
      preferences: _parseNullableString(decoded['preferences']),
      specialization: _parseNullableString(decoded['specialization']),
      bio: _parseNullableString(decoded['bio']),
      experienceYears: _parseNullableInt32(decoded['experienceYears']),
      factoryName: _parseNullableString(decoded['factoryName']),
      country: _parseNullableString(decoded['country']),
      city: _parseNullableString(decoded['city']),
      address: _parseNullableString(decoded['address']),
      productionCapacityPerMonth: _parseNullableInt32(
        decoded['productionCapacityPerMonth'],
      ),
    );
  }

  static DateTime _parseRequiredDateTime(Object? value) {
    final parsed = _parseDateTime(value);
    if (parsed == null) throw const CurrentUserParseException();
    return parsed;
  }

  static DateTime? _parseNullableDateTime(Object? value) {
    if (value == null) return null;
    final parsed = _parseDateTime(value);
    if (parsed == null) throw const CurrentUserParseException();
    return parsed;
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || !_dateTimeZonePattern.hasMatch(value)) return null;
    return DateTime.tryParse(value)?.toUtc();
  }

  static String? _parseNullableString(Object? value) {
    if (value == null) return null;
    if (value is! String) throw const CurrentUserParseException();
    return value;
  }

  static int? _parseNullableInt(Object? value) {
    if (value == null) return null;
    if (value is! int) throw const CurrentUserParseException();
    return value;
  }

  static int? _parseNullableInt32(Object? value) {
    if (value == null) return null;
    final parsed = switch (value) {
      int integer => integer,
      String string when _integerStringPattern.hasMatch(string) => int.tryParse(
        string,
      ),
      _ => null,
    };
    if (parsed == null || parsed < _int32Min || parsed > _int32Max) {
      throw const CurrentUserParseException();
    }
    return parsed;
  }
}
