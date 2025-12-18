import 'package:flutter/material.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../database/app_database.dart';
import '../../models/alumno_model.dart';

class AlumnosFormScreen extends StatefulWidget {
  final Alumno? alumno;

  const AlumnosFormScreen({super.key, this.alumno});

  @override
  State<AlumnosFormScreen> createState() => _AlumnosFormScreenState();
}

class _AlumnosFormScreenState extends State<AlumnosFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nombreCtrl;
  late TextEditingController telCtrl;
  late TextEditingController emailCtrl;

  // ➕ Nuevo: variable para el switch "activo"
  late bool activo;

  @override
  void initState() {
    super.initState();

    nombreCtrl = TextEditingController(text: widget.alumno?.nombre ?? "");
    telCtrl = TextEditingController(text: widget.alumno?.telefono ?? "");
    emailCtrl = TextEditingController(text: widget.alumno?.email ?? "");

    // Si edita → tomamos valor; si crea → activo = true
    activo = (widget.alumno?.activo ?? 1) == 1;
  }

  Future<void> guardar() async {
    if (!_formKey.currentState!.validate()) return;

    final db = await AppDatabase.database;

    final alumno = Alumno(
      id: widget.alumno?.id,
      nombre: nombreCtrl.text.trim().toUpperCase(),
      telefono: telCtrl.text.trim(),
      email: emailCtrl.text.trim(),

      // ➕ Al crear → fecha actual. Al editar → se mantiene
      fechaIngreso:
          widget.alumno?.fechaIngreso ??
          DateTime.now().toLocal().toIso8601String(),

      // ➕ Switch activo
      activo: activo ? 1 : 0,
    );

    if (widget.alumno == null) {
      await db.insert('alumnos', alumno.toMap());
    } else {
      await db.update(
        'alumnos',
        alumno.toMap(),
        where: "id = ?",
        whereArgs: [widget.alumno!.id],
      );
    }

    // ignore: use_build_context_synchronously
    Navigator.pop(context, true);
  }

  String formatearFecha(String? isoDate) {
    if (isoDate == null) return "";

    final fecha = DateTime.tryParse(isoDate);
    if (fecha == null) return "";

    return "${fecha.day.toString().padLeft(2, '0')}/"
        "${fecha.month.toString().padLeft(2, '0')}/"
        "${fecha.year}";
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.alumno != null;

    return GradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          editando ? "Editar Alumno" : "Nuevo Alumno",
          style: TextStyle(
            fontFamily: "BarlowCondensed",
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// ════════════════════════
              /// CAMPOS EXISTENTES
              /// ════════════════════════
              TextFormField(
                controller: nombreCtrl,
                decoration: InputDecoration(labelText: "Nombre completo"),
                validator: (v) => v!.isEmpty ? "Ingrese un nombre" : null,
              ),

              TextFormField(
                controller: telCtrl,
                decoration: InputDecoration(labelText: "Teléfono"),
              ),

              TextFormField(
                controller: emailCtrl,
                decoration: InputDecoration(labelText: "Email"),
              ),

              SizedBox(height: 20),

              /// ════════════════════════
              /// NUEVO 1: Fecha de ingreso (solo si edita)
              /// ════════════════════════
              if (editando) ...[
                Text(
                  "Fecha de ingreso:",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                ),
                Text(
                  formatearFecha(widget.alumno!.fechaIngreso),
                  style: const TextStyle(fontSize: 16),
                ),

                SizedBox(height: 20),
              ],

              /// ════════════════════════
              /// NUEVO 2: Switch activo (solo si edita)
              /// ════════════════════════
              if (editando)
                SwitchListTile(
                  title: Text("Alumno activo"),
                  value: activo,
                  onChanged: (v) {
                    setState(() => activo = v);
                  },
                ),

              SizedBox(height: 20),

              Center(
                child: ElevatedButton(
                  onPressed: guardar,
                  child: Text(editando ? "Guardar cambios" : "Agregar alumno"),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }
}
