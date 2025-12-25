
class ParteResumen {
  final ParteDato parte;
  final Map<String, TablaResumen> tablas;
  final List<DetalleSeccion> detallesPersonal;

  ParteResumen({
    required this.parte,
    required this.tablas,
    required this.detallesPersonal,
  });

  factory ParteResumen.fromJson(Map<String, dynamic> json) {
    return ParteResumen(
      parte: ParteDato.fromJson(json['parte']),
      tablas: (json['tablas'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, TablaResumen.fromJson(value)),
      ),
      detallesPersonal: (json['detalles_personal'] as List)
          .map((e) => DetalleSeccion.fromJson(e))
          .toList(),
    );
  }
}

class ParteDato {
  final int id;
  final String fecha;
  final String? tituloGeneral;
  final String? staffGeneral;
  final String? llamador;
  final String? rubrica;

  ParteDato({
    required this.id,
    required this.fecha,
    this.tituloGeneral,
    this.staffGeneral,
    this.llamador,
    this.rubrica,
  });

  factory ParteDato.fromJson(Map<String, dynamic> json) {
    return ParteDato(
      id: json['id'] as int,
      fecha: json['fecha'] as String,
      tituloGeneral: json['titulo_general'] as String?,
      staffGeneral: json['staff_general'] as String?,
      llamador: json['llamador'] as String?,
      rubrica: json['rubrica'] as String?,
    );
  }
}

class TablaResumen {
  final String? subtitulo;
  final List<TablaFila> datos;

  TablaResumen({
    this.subtitulo,
    required this.datos,
  });

  factory TablaResumen.fromJson(Map<String, dynamic> json) {
    return TablaResumen(
      subtitulo: json['subtitulo'] as String?,
      datos: (json['datos'] as List)
          .map((e) => TablaFila.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class TablaFila {
  final String detalle;
  final Map<String, int> valores;

  TablaFila({
    required this.detalle,
    required this.valores,
  });

  factory TablaFila.fromJson(Map<String, dynamic> json) {
    final copy = Map<String, dynamic>.from(json);
    final detalle = (copy.remove('detalle') ?? 'SIN DETALLE') as String;

    final valores = copy.map(
      (key, value) => MapEntry(key, (value as num).toInt()),
    );

    return TablaFila(detalle: detalle, valores: valores);
  }
}

class DetalleSeccion {
  final SeccionInfo seccion;
  final List<DetalleEstadoPersonal> estados;

  DetalleSeccion({
    required this.seccion,
    required this.estados,
  });

  factory DetalleSeccion.fromJson(Map<String, dynamic> json) {
    return DetalleSeccion(
      seccion: SeccionInfo.fromJson(json['seccion'] as Map<String, dynamic>),
      estados: (json['estados'] as List)
          .map((e) => DetalleEstadoPersonal.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class SeccionInfo {
  final int? id;
  final String nombre;

  SeccionInfo({
    required this.id,
    required this.nombre,
  });

  factory SeccionInfo.fromJson(Map<String, dynamic> json) {
    return SeccionInfo(
      id: json['id'] as int?, // null o int
      nombre: (json['nombre'] ?? 'SIN SECCIÓN') as String,
    );
  }
}

class DetalleEstadoPersonal {
  final String estado;
  final List<PersonaDetalle> personas;

  DetalleEstadoPersonal({
    required this.estado,
    required this.personas,
  });

  factory DetalleEstadoPersonal.fromJson(Map<String, dynamic> json) {
    return DetalleEstadoPersonal(
      estado: json['estado'] as String,
      personas: (json['personas'] as List)
          .map((e) => PersonaDetalle.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class PersonaDetalle {
  final int parteDetalleId;
  final String grado;
  final String nombreCompleto;
  final String? fechaInicio;
  final String? fechaFin;

  PersonaDetalle({
    required this.parteDetalleId,
    required this.grado,
    required this.nombreCompleto,
    this.fechaInicio,
    this.fechaFin,
  });

  factory PersonaDetalle.fromJson(Map<String, dynamic> json) {
    return PersonaDetalle(
      parteDetalleId: json['parte_detalle_id'] as int,
      grado: json['grado'] as String,
      nombreCompleto: json['nombre_completo'] as String,
      fechaInicio: json['fecha_inicio'] as String?,
      fechaFin: json['fecha_fin'] as String?,
    );
  }
}
