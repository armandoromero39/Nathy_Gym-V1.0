class Pago {
  int? id;
  int alumnoId;
  double monto;
  String fechaPago;
  String mesCorrespondiente;
  String? metodo;
  String? observacion;

  Pago({
    this.id,
    required this.alumnoId,
    required this.monto,
    required this.fechaPago,
    required this.mesCorrespondiente,
    this.metodo,
    this.observacion,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'alumno_id': alumnoId,
    'monto': monto,
    'fecha_pago': fechaPago,
    'mes_correspondiente': mesCorrespondiente,
    'metodo': metodo,
    'observacion': observacion,
  };

  factory Pago.fromMap(Map<String, dynamic> map) => Pago(
    id: map['id'],
    alumnoId: map['alumno_id'],
    monto: map['monto'],
    fechaPago: map['fecha_pago'],
    mesCorrespondiente: map['mes_correspondiente'],
    metodo: map['metodo'],
    observacion: map['observacion'],
  );
}
