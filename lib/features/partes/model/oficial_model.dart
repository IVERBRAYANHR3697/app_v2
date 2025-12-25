class Oficial {
  final int id;
  final String grade;
  final String name;
  final String? patSurname;
  final String? matSurname;
  final int? estadoId;
  final String? estadoNombre;
  final String? code;
  final int departamentoId;

  Oficial({
    required this.id,
    required this.grade,
    required this.name,
    this.patSurname,
    this.matSurname,
    this.estadoId,
    this.estadoNombre,
    this.code,
    required this.departamentoId,
  });

  factory Oficial.fromJson(Map<String, dynamic> json) {
    return Oficial(
      id: json['id'] ?? 0,
      grade: json['grade'] ?? '',
      name: json['name'] ?? '',
      patSurname: json['pat_surname'],
      matSurname: json['mat_surname'],
      estadoId: json['estado'] != null && json['estado'] is Map
          ? json['estado']['id']
          : null,
      estadoNombre: json['estado'] != null && json['estado'] is Map
          ? json['estado']['nombre']
          : null,
      code: json['code'],
      departamentoId: json['departamento_id'] ?? 0,
    );
  }

  Oficial copyWith({
    int? id,
    String? grade,
    String? name,
    String? patSurname,
    String? matSurname,
    int? estadoId,
    String? estadoNombre,
    String? code,
    int? departamentoId,
  }) {
    return Oficial(
      id: id ?? this.id,
      grade: grade ?? this.grade,
      name: name ?? this.name,
      patSurname: patSurname ?? this.patSurname,
      matSurname: matSurname ?? this.matSurname,
      estadoId: estadoId ?? this.estadoId,
      estadoNombre: estadoNombre ?? this.estadoNombre,
      code: code ?? this.code,
      departamentoId: departamentoId ?? this.departamentoId,
    );
  }

  String get nombreCompleto =>
      '$grade $name ${patSurname ?? ''} ${matSurname ?? ''}';
}
