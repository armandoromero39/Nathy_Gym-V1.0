class AlumnoPromo {
  final int? id;
  final int alumnoId;
  final int promoId;
  final String fechaInscripcion;

  AlumnoPromo({
    this.id,
    required this.alumnoId,
    required this.promoId,
    required this.fechaInscripcion,
  });

  static const tableName = 'alumno_promo';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alumno_id': alumnoId,
      'promo_id': promoId,
      'fecha_inscripcion': fechaInscripcion,
    };
  }

  factory AlumnoPromo.fromMap(Map<String, dynamic> map) {
    return AlumnoPromo(
      id: map['id'],
      alumnoId: map['alumno_id'],
      promoId: map['promo_id'],
      fechaInscripcion: map['fecha_inscripcion'],
    );
  }
}
