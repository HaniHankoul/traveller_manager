import 'package:equatable/equatable.dart';

class UserEntity extends Equatable {
  final String id;
  final String fullName;
  final String email;
  final String contactEmail;
  final String initials;
  final bool isSignedIn;

  const UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.contactEmail,
    required this.initials,
    required this.isSignedIn,
  });

  String get firstName => fullName.split(' ').first;

  String get maskedEmail {
    final parts = email.split('@');
    if (parts.length != 2 || parts[0].isEmpty) return email;
    return '${parts[0][0]}•••@${parts[1]}';
  }

  UserEntity copyWith({
    String? fullName,
    String? email,
    String? contactEmail,
    String? initials,
    bool? isSignedIn,
  }) {
    return UserEntity(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      contactEmail: contactEmail ?? this.contactEmail,
      initials: initials ?? this.initials,
      isSignedIn: isSignedIn ?? this.isSignedIn,
    );
  }

  @override
  List<Object?> get props => [id, fullName, email, contactEmail, initials, isSignedIn];
}
