class Estado {
  final int id;
  final int? departamentoId;
  final String nombre;
  final String? grupoTabla;      
  final DateTime? createdAt;     
  final DateTime? updatedAt;     

  Estado({
    required this.id,
    this.departamentoId,
    required this.nombre,
    this.grupoTabla,
    this.createdAt,
    this.updatedAt,
  });

  factory Estado.fromJson(Map<String, dynamic> json) {
    return Estado(
      id: json['id'] ?? 0,
      departamentoId: json['departamento_id'] as int?,  
      nombre: json['nombre'] ?? '',
      grupoTabla: json['grupo_tabla'] as String?,  
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
    );
  }

  Estado copyWith({
    int? id,
    int? departamentoId,
    String? nombre,
    String? grupoTabla,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Estado(
      id: id ?? this.id,
      departamentoId: departamentoId ?? this.departamentoId,
      nombre: nombre ?? this.nombre,
      grupoTabla: grupoTabla ?? this.grupoTabla,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() {
    return 'Estado(id: $id, departamentoId: $departamentoId, '
        'nombre: $nombre, grupoTabla: $grupoTabla, '
        'createdAt: $createdAt, updatedAt: $updatedAt)';
  }
}

