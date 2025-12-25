class ParteDetallado {
  final int parteId;
  final DateTime date;
  final int departamentoId;
  final String departamentoName;
  final String? tituloGeneral;
  final List<EstadoDetalle> estados;

  ParteDetallado({
    required this.parteId,
    required this.date,
    required this.departamentoId,
    required this.departamentoName,
    required this.tituloGeneral,
    required this.estados,
  });

  factory ParteDetallado.fromJson(Map<String, dynamic> json) {
    return ParteDetallado(
      parteId: json['parte_id'] as int,
      date: DateTime.parse(json['date'] as String),
      departamentoId: json['departamento_id'] as int,
      departamentoName: json['departamento_name'] as String,
      tituloGeneral: json['titulo_general'] as String?,
      estados: (json['estados'] as List<dynamic>)
          .map((e) => EstadoDetalle.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class EstadoDetalle {
  final String estado;
  final List<StaffDetalle> staff;

  EstadoDetalle({
    required this.estado,
    required this.staff,
  });

  factory EstadoDetalle.fromJson(Map<String, dynamic> json) {
    return EstadoDetalle(
      estado: json['estado'] as String,
      staff: (json['staff'] as List<dynamic>)
          .map((s) => StaffDetalle.fromJson(s as Map<String, dynamic>))
          .toList(),
    );
  }
}

class StaffDetalle {
  final int detalleId;

  final int staffId;

  final String grade;
  final String name;
  final String patSurname;
  final String matSurname;
  final String? arma;

  final List<Map<String, dynamic>> extras;

  StaffDetalle({
    required this.detalleId,
    required this.staffId,
    required this.grade,
    required this.name,
    required this.patSurname,
    required this.matSurname,
    required this.arma,
    required this.extras,
  });

  factory StaffDetalle.fromJson(Map<String, dynamic> json) {
    return StaffDetalle(
      detalleId: json['detalle_id'] as int,         
      staffId: json['id'] as int,                
      grade: json['grade'] as String,
      name: json['name'] as String,
      patSurname: json['pat_surname'] as String,
      matSurname: json['mat_surname'] as String,
      arma: json['arma'] as String?,
      extras: (json['extras'] as List<dynamic>?)
              ?.map((e) => {
                    'clave': e['clave'] as String,
                    'valor': e['valor'] as String?,
                  })
              .toList() ??
          [],
    );
  }

  String get nombreCompleto => '$grade $name $patSurname $matSurname';
}
