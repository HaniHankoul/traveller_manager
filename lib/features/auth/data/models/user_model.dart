import 'package:traveller_manager/features/auth/domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.fullName,
    required super.email,
    required super.contactEmail,
    required super.initials,
    required super.isSignedIn,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as String,
      fullName: map['full_name'] as String,
      email: map['email'] as String,
      contactEmail: map['contact_email'] as String,
      initials: map['initials'] as String,
      isSignedIn: (map['is_signed_in'] as int? ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap({String? password}) {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'contact_email': contactEmail,
      if (password != null) 'password': password,
      'initials': initials,
      'is_signed_in': isSignedIn ? 1 : 0,
    };
  }
}
