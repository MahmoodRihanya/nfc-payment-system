import 'package:equatable/equatable.dart';

enum DashboardRole { superAdmin, businessAdmin, other }

DashboardRole roleFromString(String role) {
  switch (role) {
    case 'SUPER_ADMIN':
      return DashboardRole.superAdmin;
    case 'BUSINESS_ADMIN':
      return DashboardRole.businessAdmin;
    default:
      return DashboardRole.other;
  }
}

abstract class AuthState extends Equatable {
  const AuthState();
  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final DashboardRole role;
  final String email;
  const AuthAuthenticated({required this.role, required this.email});
  @override
  List<Object?> get props => [role, email];
}

class AuthUnauthenticated extends AuthState {}

class AuthSessionExpired extends AuthState {
  const AuthSessionExpired();
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);
  @override
  List<Object?> get props => [message];
}
