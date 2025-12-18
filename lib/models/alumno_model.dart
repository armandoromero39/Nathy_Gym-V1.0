class Alumno {
  final int? id;
  final String nombre;
  final String? telefono;
  final String? email;
  final String? fechaIngreso; // se escribe fechaIngreso para mantener estilo camelCase
  final int activo;

  Alumno({
    this.id,
    required this.nombre,
    this.telefono,
    this.email,
    this.fechaIngreso,
    this.activo = 1,
  });

  static const String tableName = 'alumnos';

  // ---------- Convertir a Map ----------
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'telefono': telefono,
      'email': email,
      'fecha_ingreso': fechaIngreso,
      'activo': activo,
    };
  }

  // ---------- Construir desde Map ----------
  factory Alumno.fromMap(Map<String, dynamic> map) {
    return Alumno(
      id: map['id'],
      nombre: map['nombre'],
      telefono: map['telefono'],
      email: map['email'],
      fechaIngreso: map['fecha_ingreso'],
      activo: map['activo'] ?? 1,
    );
  }

  // ---------- Copiar con cambios ----------
  Alumno copyWith({
    int? id,
    String? nombre,
    String? telefono,
    String? email,
    String? fechaIngreso,
    int? activo,
  }) {
    return Alumno(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      telefono: telefono ?? this.telefono,
      email: email ?? this.email,
      fechaIngreso: fechaIngreso ?? this.fechaIngreso,
      activo: activo ?? this.activo,
    );
  }
}
