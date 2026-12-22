import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:campus_events_clubs/features/auth/domain/user.dart';

/// Converts a [User] to a Firestore document map.
Map<String, dynamic> userToFirestore(User user) {
  return <String, dynamic>{
    'id': user.id,
    'fullName': user.fullName,
    'email': user.email,
    'programme': user.programme,
    'role': user.role.name,
    'createdAt': Timestamp.fromDate(user.createdAt),
  };
}

/// Converts a Firestore document map to a [User].
///
/// Throws a [FormatException] when a required field is missing or invalid.
User userFromFirestore(Map<String, dynamic> data) {
  final Object? rawRole = data['role'];
  final UserRole? role = UserRole.values
      .where((UserRole value) => value.name == rawRole)
      .firstOrNull;
  if (role == null) {
    throw FormatException('Invalid or missing user role: $rawRole');
  }

  return User(
    id: _requiredString(data, 'id'),
    fullName: _requiredString(data, 'fullName'),
    email: _requiredString(data, 'email'),
    programme: _requiredString(data, 'programme'),
    role: role,
    createdAt: _requiredDate(data['createdAt'], 'createdAt'),
  );
}

String _requiredString(Map<String, dynamic> data, String key) {
  final Object? value = data[key];
  if (value is! String) {
    throw FormatException('Missing or invalid field: $key');
  }
  return value;
}

DateTime _requiredDate(Object? value, String key) {
  if (value is Timestamp) {
    return value.toDate();
  }
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.parse(value);
  }
  throw FormatException('Missing or invalid field: $key');
}
