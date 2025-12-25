class LoginResponse {
  final int status;
  final String message;
  final String token;
  final User user;

  LoginResponse({
    required this.status,
    required this.message,
    required this.token,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      status: json['status'],
      message: json['message'],
      token: json['token'],
      user: User.fromJson(json['user']),
    );
  }
}

class User {
  final int id;
  final int idStaff;
  final String nombre;
  final int departamentoId;
  final String departamento;
  final String grado;
  final String role;
  final bool status;
  final bool forcePasswordChange;

  User({
    required this.id,
    required this.idStaff,
    required this.nombre,
    required this.departamentoId,
    required this.departamento,
    required this.grado,
    required this.role,
    required this.status,
    required this.forcePasswordChange,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      idStaff: json['id_staff'],
      nombre: json['nombre'],
      departamentoId: json['departamento_id'],
      departamento: json['departamento'],
      grado: json['grado'],
      role: json['role'],
      status: json['status'] == true || json['status'] == 1,
      forcePasswordChange:
          json['change'] == true ||
          json['change'] == 1 ||
          json['change'] == "1",
    );
  }

  User copyWith({
    int? id,
    int? idStaff,
    String? nombre,
    int? departamentoId,
    String? departamento,
    String? grado,
    String? role,
    bool? status,
    bool? forcePasswordChange,
  }) {
    return User(
      id: id ?? this.id,
      idStaff: idStaff ?? this.idStaff,
      nombre: nombre ?? this.nombre,
      departamentoId: departamentoId ?? this.departamentoId,
      departamento: departamento ?? this.departamento,
      grado: grado ?? this.grado,
      role: role ?? this.role,
      status: status ?? this.status,
      forcePasswordChange: forcePasswordChange ?? this.forcePasswordChange,
    );
  }
}
