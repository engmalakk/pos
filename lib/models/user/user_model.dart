class User {
  final int? id;
  final String username;
  final String password;
  final String role;
  final DateTime? createdAt;

  User({
    this.id,
    required this.username,
    required this.password,
    required this.role,
    this.createdAt,
  });


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'username': username,
      'password': password,
      'role': role,
      'created_at': createdAt?.toIso8601String(),
    };
  }

 
  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id']?.toInt(),
      username: map['username'] ?? '',
      password: map['password'] ?? '',
      role: map['role'] ?? 'viewer',
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at']) 
          : null,
    );
  }


  User copyWith({
    int? id,
    String? username,
    String? password,
    String? role,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      username: username ?? this.username,
      password: password ?? this.password,
      role: role ?? this.role,
      createdAt: createdAt ?? this.createdAt,
    );
  }


  bool get isAdmin => role == 'admin';

 
  bool get isCashier => role == 'cashier';


  bool get isViewer => role == 'viewer';


  String get roleDisplay {
    switch (role) {
      case 'admin':
        return 'Administrator';
      case 'cashier':
        return 'Cashier';
      case 'viewer':
        return 'Viewer';
      default:
        return role;
    }
  }

 
  bool canAccess(String feature) {
    if (isAdmin) return true;
    
    switch (role) {
      case 'cashier':
        return ['Sales', 'Customers', 'Invoices', 'Reports', 'Returns'].contains(feature);
      case 'viewer':
        return ['Reports'].contains(feature);
      default:
        return false;
    }
  }

  @override
  String toString() {
    return 'User(id: $id, username: $username, role: $role, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.id == id &&
        other.username == username &&
        other.role == role;
  }

  @override
  int get hashCode {
    return id.hashCode ^ username.hashCode ^ role.hashCode;
  }
}
