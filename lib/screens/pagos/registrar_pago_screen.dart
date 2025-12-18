import 'package:flutter/material.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../database/app_database.dart';
import '../../models/alumno_model.dart';

class RegistrarPagoScreen extends StatefulWidget {
  final Map<String, dynamic>? pago; // si viene, estamos editando

  const RegistrarPagoScreen({super.key, this.pago});

  @override
  State<RegistrarPagoScreen> createState() => _RegistrarPagoScreenState();
}

class _RegistrarPagoScreenState extends State<RegistrarPagoScreen> {
  final _formKey = GlobalKey<FormState>();
  List<Alumno> alumnos = [];

  Alumno? alumnoSeleccionado;
  String? mesSeleccionado;
  String metodoPago = "Efectivo";

  final montoController = TextEditingController();
  final observacionController = TextEditingController();

  bool cargandoAlumnos = true;

  @override
  void initState() {
    super.initState();
    cargarAlumnos();
  }

  @override
  void dispose() {
    montoController.dispose();
    observacionController.dispose();
    super.dispose();
  }

  Future<void> cargarAlumnos() async {
    final db = await AppDatabase.database;
    final data = await db.query('alumnos', orderBy: 'nombre ASC');
    final lista = data.map((e) => Alumno.fromMap(e)).toList();

    setState(() {
      alumnos = lista;
      cargandoAlumnos = false;
    });

    // Si estamos editando, precargar selección y campos
    if (widget.pago != null) {
      final pago = widget.pago!;
      // monto y observación
      montoController.text = (pago['monto'] ?? '').toString();
      observacionController.text = pago['observacion'] ?? '';
      mesSeleccionado = pago['mes_correspondiente'];
      metodoPago = pago['metodo'] ?? 'Efectivo';

      // buscar alumno por id dentro de la lista cargada
      final alumnoId = pago['alumno_id'];
      if (alumnoId != null) {
        final found =
            alumnos.firstWhere((a) => a.id == alumnoId, orElse: () => Alumno(id: alumnoId, nombre: "Alumno desconocido"));
        setState(() {
          alumnoSeleccionado = found;
        });
      }
    }
  }

  Future<void> guardarPago() async {
    if (!_formKey.currentState!.validate()) return;
    if (alumnoSeleccionado == null) return;

    final db = await AppDatabase.database;

    final mapa = {
      'alumno_id': alumnoSeleccionado!.id,
      'monto': double.parse(montoController.text),
      'fecha_pago': DateTime.now().toLocal().toIso8601String(),
      'mes_correspondiente': mesSeleccionado!,
      'metodo': metodoPago,
      'observacion': observacionController.text,
    };

    if (widget.pago == null) {
      // insertar
      await db.insert('pagos', mapa);
    } else {
      // actualizar (se asume que widget.pago!['id'] existe)
      await db.update(
        'pagos',
        mapa,
        where: 'id = ?',
        whereArgs: [widget.pago!['id']],
      );
    }

    // ignore: use_build_context_synchronously
    Navigator.pop(context, true); // avisar a la lista para recargar
  }

  Future<void> eliminarPagoConfirm(Map<String, dynamic> pago) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Eliminar pago'),
        content: Text('¿Eliminar el pago de ${pago['monto']}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: Text('Eliminar', style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmado == true) {
      final db = await AppDatabase.database;
      await db.delete('pagos', where: 'id = ?', whereArgs: [pago['id']]);
      // ignore: use_build_context_synchronously
      Navigator.pop(context, true); // avisar que algo cambió
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text(widget.pago == null ? "Registrar Pago" : "Editar Pago", style: TextStyle(
      fontFamily: "BarlowCondensed",
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),)),
      body: cargandoAlumnos
          ? const Center(child: CircularProgressIndicator())
          : alumnos.isEmpty
              ? const Center(child: Text("No hay alumnos registrados. Agrega alumnos antes de registrar pagos."))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      children: [
                        /// SELECCIONAR ALUMNO
                        DropdownButtonFormField<Alumno>(
                          decoration: const InputDecoration(labelText: "Alumno"),
                          items: alumnos.map((a) {
                            return DropdownMenuItem(
                              value: a,
                              child: Text(a.nombre),
                            );
                          }).toList(),
                          initialValue: alumnoSeleccionado,
                          onChanged: (value) => setState(() {
                            alumnoSeleccionado = value;
                          }),
                          validator: (value) => value == null ? "Seleccione un alumno" : null,
                        ),

                        const SizedBox(height: 16),

                        /// MONTO
                        TextFormField(
                          controller: montoController,
                          keyboardType: TextInputType.numberWithOptions(decimal: true),
                          decoration: const InputDecoration(labelText: "Monto"),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Ingrese un monto";
                            }
                            if (double.tryParse(value) == null) {
                              return "Monto inválido";
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 16),

                        /// MES CORRESPONDIENTE
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(labelText: "Mes correspondiente"),
                          items: [
                            "Enero",
                            "Febrero",
                            "Marzo",
                            "Abril",
                            "Mayo",
                            "Junio",
                            "Julio",
                            "Agosto",
                            "Septiembre",
                            "Octubre",
                            "Noviembre",
                            "Diciembre",
                          ].map((mes) {
                            return DropdownMenuItem(
                              value: mes,
                              child: Text(mes),
                            );
                          }).toList(),
                          initialValue: mesSeleccionado,
                          onChanged: (value) => setState(() {
                            mesSeleccionado = value;
                          }),
                          validator: (value) => value == null ? "Seleccione un mes" : null,
                        ),

                        const SizedBox(height: 16),

                        /// MÉTODO DE PAGO
                        DropdownButtonFormField<String>(
                          decoration: const InputDecoration(labelText: "Método de pago"),
                          items: ["Efectivo", "Transferencia", "Tarjeta"].map((m) {
                            return DropdownMenuItem(value: m, child: Text(m));
                          }).toList(),
                          initialValue: metodoPago,
                          onChanged: (value) => setState(() {
                            metodoPago = value!;
                          }),
                        ),

                        const SizedBox(height: 16),

                        /// OBSERVACIÓN
                        TextFormField(
                          controller: observacionController,
                          decoration: const InputDecoration(labelText: "Observación (opcional)"),
                        ),

                        const SizedBox(height: 32),

                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: guardarPago,
                                child: Text(widget.pago == null ? "Registrar Pago" : "Guardar cambios"),
                              ),
                            ),
                            if (widget.pago != null) ...[
                              const SizedBox(width: 12),
                              OutlinedButton(
                                onPressed: () => eliminarPagoConfirm(widget.pago!),
                                child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
                              )
                            ]
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
    ),    
    );
  }
}
