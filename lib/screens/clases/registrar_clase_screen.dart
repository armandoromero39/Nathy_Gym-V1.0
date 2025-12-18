import 'package:flutter/material.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../database/app_database.dart';

class RegistrarClaseScreen extends StatefulWidget {
  final Map<String, dynamic>? clase;

  const RegistrarClaseScreen({super.key, this.clase});

  @override
  State<RegistrarClaseScreen> createState() => _RegistrarClaseScreenState();
}

class _RegistrarClaseScreenState extends State<RegistrarClaseScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController descripcionController = TextEditingController();
  final TextEditingController horarioController = TextEditingController();
  final TextEditingController cupoController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.clase != null) {
      nombreController.text = widget.clase!["nombre"] ?? "";
      descripcionController.text = widget.clase!["descripcion"] ?? "";
      horarioController.text = widget.clase!["horario"] ?? "";
      cupoController.text = widget.clase!["cupo"].toString();
    }
  }

  Future<void> guardarClase() async {
    if (!_formKey.currentState!.validate()) return;

    final db = await AppDatabase.database;

    final datos = {
      "nombre": nombreController.text.trim().toUpperCase(),
      "descripcion": descripcionController.text.trim(),
      "horario": horarioController.text.trim(),
      "cupo": int.tryParse(cupoController.text) ?? 0,
    };

    if (widget.clase == null) {
      // Crear nueva
      await db.insert("clases", datos);
    } else {
      // Editar existente
      await db.update(
        "clases",
        datos,
        where: "id = ?",
        whereArgs: [widget.clase!["id"]],
      );
    }

    // ignore: use_build_context_synchronously
    Navigator.pop(context, true); // para actualizar la lista
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.clase != null;

    return GradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
      title: Text(editando ? "Editar Clase" : "Nueva Clase", style: TextStyle(
      fontFamily: "BarlowCondensed",
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nombreController,
                decoration: InputDecoration(
                  labelText: "Nombre",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v!.isEmpty ? "Ingrese un nombre para la clase" : null,
              ),

              SizedBox(height: 16),

              TextFormField(
                controller: descripcionController,
                decoration: InputDecoration(
                  labelText: "Descripción",
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),

              SizedBox(height: 16),

              TextFormField(
                controller: horarioController,
                decoration: InputDecoration(
                  labelText: "Horario (ej: Lunes 18:00)",
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v!.isEmpty ? "Ingrese un horario" : null,
              ),

              SizedBox(height: 16),

              TextFormField(
                controller: cupoController,
                decoration: InputDecoration(
                  labelText: "Cupo",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v!.isEmpty ? "Ingrese un cupo" : null,
              ),

              SizedBox(height: 30),

              ElevatedButton(
                onPressed: guardarClase,
                child: Text(
                  editando ? "Guardar Cambios" : "Crear Clase",
                  style: TextStyle(fontSize: 18),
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
