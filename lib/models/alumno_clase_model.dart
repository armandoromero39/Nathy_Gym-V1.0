class AlumnoClase {
  final int? id;
  final int alumnoId;
  final int claseId;
  final String fechaInscripcion;

  AlumnoClase({
    this.id,
    required this.alumnoId,
    required this.claseId,
    required this.fechaInscripcion,
  });

  static const tableName = 'alumno_clase';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'alumno_id': alumnoId,
      'clase_id': claseId,
      'fecha_inscripcion': fechaInscripcion,
    };
  }

  factory AlumnoClase.fromMap(Map<String, dynamic> map) {
    return AlumnoClase(
      id: map['id'],
      alumnoId: map['alumno_id'],
      claseId: map['clase_id'],
      fechaInscripcion: map['fecha_inscripcion'],
    );
  }
}
