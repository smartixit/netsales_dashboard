import 'package:flutter/foundation.dart';

@immutable
class DashboardUserProfile {
  const DashboardUserProfile({
    required this.name,
    this.subtitle,
    this.avatarUrl,
    this.initials,
    this.email,
    this.phoneNumber,
    this.accountStatus,
    this.isActive,
    this.twoFactorEnabled,
  });

  final String name;
  final String? subtitle;
  final String? avatarUrl;
  final String? initials;
  final String? email;
  final String? phoneNumber;
  final String? accountStatus;
  final bool? isActive;
  final bool? twoFactorEnabled;
}
