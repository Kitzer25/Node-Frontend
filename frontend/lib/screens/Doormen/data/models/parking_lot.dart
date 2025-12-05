class ParkingLot {
  final int idEstacionamiento;
  final int? idModerador;
  final String nombre;
  final DateTime fechaCreacion;
  final int capacidadAuto;
  final int capacidadMoto;
  final int capacidadBici;
  final String estado;
  final int ocupadosAuto;
  final int ocupadosMoto;
  final int ocupadosBici;

  ParkingLot({
    required this.idEstacionamiento,
    required this.idModerador,
    required this.nombre,
    required this.fechaCreacion,
    required this.capacidadAuto,
    required this.capacidadMoto,
    required this.capacidadBici,
    required this.estado,
    required this.ocupadosAuto,
    required this.ocupadosMoto,
    required this.ocupadosBici,
  });

  factory ParkingLot.fromJson(Map<String, dynamic> json) {
    return ParkingLot(
      idEstacionamiento: json['id_estacionamiento'],
      idModerador: json['id_moderador'],
      nombre: json['nombre'],
      fechaCreacion: DateTime.parse(json['fecha_creacion']),
      capacidadAuto: json['capacidad_auto'],
      capacidadMoto: json['capacidad_moto'],
      capacidadBici: json['capacidad_bici'],
      estado: json['estado'],
      ocupadosAuto: json['ocupados_auto'],
      ocupadosMoto: json['ocupados_moto'],
      ocupadosBici: json['ocupados_bici'],
    );
  }

  int get totalCapacidad => capacidadAuto + capacidadMoto + capacidadBici;

  int get totalOcupados => ocupadosAuto + ocupadosMoto + ocupadosBici;

  double get porcentajeOcupado =>
      totalCapacidad == 0 ? 0 : (totalOcupados / totalCapacidad);

  double get porcentajeLibre => 1 - porcentajeOcupado;

  int get autosDisponibles => capacidadAuto - ocupadosAuto;
  int get motosDisponibles => capacidadMoto - ocupadosMoto;
  int get bicisDisponibles => capacidadBici - ocupadosBici;
}
