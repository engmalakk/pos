class Warehouse {
  final int? id;
  final String name;
  final String? location;
  final DateTime? createdAt;

  Warehouse({
    this.id,
    required this.name,
    this.location,
    this.createdAt,
  });


  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'created_at': createdAt?.toIso8601String(),
    };
  }


  factory Warehouse.fromMap(Map<String, dynamic> map) {
    return Warehouse(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      location: map['location'],
      createdAt: map['created_at'] != null 
          ? DateTime.parse(map['created_at']) 
          : null,
    );
  }

 
  Warehouse copyWith({
    int? id,
    String? name,
    String? location,
    DateTime? createdAt,
  }) {
    return Warehouse(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
    );
  }


  String get displayText {
    if (location != null && location!.isNotEmpty) {
      return '$name - $location';
    }
    return name;
  }

  @override
  String toString() {
    return 'Warehouse(id: $id, name: $name, location: $location, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Warehouse &&
        other.id == id &&
        other.name == name &&
        other.location == location;
  }

  @override
  int get hashCode {
    return id.hashCode ^ name.hashCode ^ location.hashCode;
  }
}
