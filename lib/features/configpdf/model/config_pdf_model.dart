class ConfigPdf {
  final int departamentoId;
  final bool exists;
  final String tituloGeneral;
  final String tituloTabla1;
  final String tituloTabla2;
  final String tituloTabla3;
  final String codigo;
  final String staffGeneral;

  ConfigPdf({
    required this.departamentoId,
    required this.exists,
    required this.tituloGeneral,
    required this.tituloTabla1,
    required this.tituloTabla2,
    required this.tituloTabla3,
    required this.codigo,
    required this.staffGeneral,
  });

  factory ConfigPdf.fromJson(Map<String, dynamic> json) {
    final data = (json['data'] ?? {}) as Map<String, dynamic>;
    return ConfigPdf(
      departamentoId: (json['departamento_id'] ?? 0) as int,
      exists: (json['exists'] ?? false) as bool,
      tituloGeneral: (data['titulo_general'] ?? '') as String,
      tituloTabla1: (data['titulo_tabla_1'] ?? '') as String,
      tituloTabla2: (data['titulo_tabla_2'] ?? '') as String,
      tituloTabla3: (data['titulo_tabla_3'] ?? '') as String,
      codigo: (data['codigo'] ?? '') as String,
      staffGeneral: (data['staffGeneral'] ?? '') as String,
    );
  }


  Map<String, dynamic> toBody() => {
    'departamento_id': departamentoId,
    'titulo_general': tituloGeneral,
    'titulo_tabla_1': tituloTabla1,
    'titulo_tabla_2': tituloTabla2,
    'titulo_tabla_3': tituloTabla3,
    'codigo': codigo,
    'staffGeneral': staffGeneral,
  };

  ConfigPdf copyWith({
    int? departamentoId,
    bool? exists,
    String? tituloGeneral,
    String? tituloTabla1,
    String? tituloTabla2,
    String? tituloTabla3,
    String? codigo,
    String? staffGeneral,
  }) {
    return ConfigPdf(
      departamentoId: departamentoId ?? this.departamentoId,
      exists: exists ?? this.exists,
      tituloGeneral: tituloGeneral ?? this.tituloGeneral,
      tituloTabla1: tituloTabla1 ?? this.tituloTabla1,
      tituloTabla2: tituloTabla2 ?? this.tituloTabla2,
      tituloTabla3: tituloTabla3 ?? this.tituloTabla3,
      codigo: codigo ?? this.codigo,
      staffGeneral: staffGeneral ?? this.staffGeneral,
    );
  }
}
