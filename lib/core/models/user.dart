/// User model matching backend data structure
class User {
  final String id;
  final String email;
  final String name;
  final int points;
  final String? avatarUrl;
  final List<String> roles;
  final DateTime? lastLogin;
  final bool isActive;
  
  const User({
    required this.id,
    required this.email,
    required this.name,
    required this.points,
    this.avatarUrl,
    this.roles = const [],
    this.lastLogin,
    this.isActive = true,
  });
  
  /// Create User from JSON (from API response)
  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString() ?? '',
      email: json['email'] ?? '',
      name: json['name'] ?? json['username'] ?? '',
      points: json['points'] ?? 0,
      avatarUrl: json['avatarUrl'] ?? json['avatar_url'],
      roles: List<String>.from(json['roles'] ?? []),
      lastLogin: json['lastLogin'] != null 
          ? DateTime.tryParse(json['lastLogin'])
          : null,
      isActive: json['isActive'] ?? json['is_active'] ?? true,
    );
  }
  
  /// Convert User to JSON (for storage/API requests)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'points': points,
      'avatarUrl': avatarUrl,
      'roles': roles,
      'lastLogin': lastLogin?.toIso8601String(),
      'isActive': isActive,
    };
  }
  
  /// Create a copy with updated fields
  User copyWith({
    String? id,
    String? email,
    String? name,
    int? points,
    String? avatarUrl,
    List<String>? roles,
    DateTime? lastLogin,
    bool? isActive,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      points: points ?? this.points,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      roles: roles ?? this.roles,
      lastLogin: lastLogin ?? this.lastLogin,
      isActive: isActive ?? this.isActive,
    );
  }
  
  /// Get display name (first name or full name)
  String get displayName {
    final parts = name.split(' ');
    return parts.isNotEmpty ? parts.first : email.split('@').first;
  }
  
  /// Get initials for avatar
  String get initials {
    final parts = name.split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    } else if (parts.isNotEmpty) {
      return parts.first.substring(0, 1).toUpperCase();
    } else {
      return email.substring(0, 1).toUpperCase();
    }
  }
  
  /// Check if user has a specific role
  bool hasRole(String role) {
    return roles.contains(role);
  }
  
  /// Check if user is admin
  bool get isAdmin => hasRole('admin') || hasRole('administrator');
  
  /// Check if user is moderator
  bool get isModerator => hasRole('moderator') || hasRole('mod');
  
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }
  
  @override
  int get hashCode => id.hashCode;
  
  @override
  String toString() {
    return 'User(id: $id, email: $email, name: $name, points: $points)';
  }
} 