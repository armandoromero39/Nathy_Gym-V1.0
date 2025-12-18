class Clase {
  final int? id;
  final String nombre;
  final String? descripcion;
  final String? horario;
  final int? cupo;

  Clase({
    this.id,
    required this.nombre,
    this.descripcion,
    this.horario,
    this.cupo,
  });

  static const tableName = 'clases';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'horario': horario,
      'cupo': cupo,
    };
  }

  factory Clase.fromMap(Map<String, dynamic> map) {
    return Clase(
      id: map['id'],
      nombre: map['nombre'],
      descripcion: map['descripcion'],
      horario: map['horario'],
      cupo: map['cupo'],
    );
  }
}
