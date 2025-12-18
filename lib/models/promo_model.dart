class Promo {
  final int? id;
  final String nombre;
  final String? descripcion;
  final double precio;
  final String? clasesIncluidas; 
  final String? fechaInicio;
  final String? fechaFin;
  final int activa;

  Promo({
    this.id,
    required this.nombre,
    this.descripcion,
    required this.precio,
    this.clasesIncluidas,
    this.fechaInicio,
    this.fechaFin,
    this.activa = 1,
  });

  static const tableName = 'promos';

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'clases_incluidas': clasesIncluidas,
      'fecha_inicio': fechaInicio,
      'fecha_fin': fechaFin,
      'activa': activa,
    };
  }

  factory Promo.fromMap(Map<String, dynamic> map) {
    return Promo(
      id: map['id'],
      nombre: map['nombre'],
      descripcion: map['descripcion'],
      precio: map['precio'],
      clasesIncluidas: map['clases_incluidas'],
      fechaInicio: map['fecha_inicio'],
      fechaFin: map['fecha_fin'],
      activa: map['activa'] ?? 1,
    );
  }
}
