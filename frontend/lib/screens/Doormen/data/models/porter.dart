class Porter {
  final String correo;
  final String dni;
  final String nombre;
  final String apellido;
  final String sexo;
  final String turno;
  final bool registrado;
  final DateTime fechaCreacion;

  Porter({
    required this.correo,
    required this.dni,
    required this.nombre,
    required this.apellido,
    required this.sexo,
    required this.turno,
    required this.registrado,
    required this.fechaCreacion,
  });

  factory Porter.fromJson(Map<String, dynamic> json) {
    return Porter(
      correo: json['correo'],
      dni: json['dni'],
      nombre: json['nombre'],
      apellido: json['apellido'],
      sexo: json['sexo'],
      turno: json['turno'],
      registrado: json['registrado'],
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
    );
  }
}
