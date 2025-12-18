//lib/screens/inscripciones/inscribir_alumno_screen.dart
import 'package:flutter/material.dart';
import 'package:nathy_gym/services/alumno_clase_service.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../models/alumno_model.dart';
import '../../models/clase_model.dart';
import '../../services/alumnos_service.dart';
import '../../services/clases_service.dart';

class InscribirAlumnoScreen extends StatefulWidget {
  final Map<String, dynamic> clase;
  final bool soloEstaClase; // <--- aquí definimos el parámetro
  const InscribirAlumnoScreen({
    required this.clase,
    this.soloEstaClase = false, // por defecto funciona modo normal
    super.key,
  });
  @override
  State<InscribirAlumnoScreen> createState() => _InscribirAlumnoScreenState();
}

class _InscribirAlumnoScreenState extends State<InscribirAlumnoScreen> {
  List<Alumno> alumnos = [];
  List<Clase> clases = [];
  Alumno? alumnoSeleccionado;
  Clase? claseSeleccionada;
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    setState(() => cargando = true);
    final a = await AlumnosService.getAlumnos();
    final c = await ClasesService.getClases();
    setState(() {
      alumnos = a;
      clases = c;
      // 🔥 Si viene desde alumnos_inscriptos_screen
      if (widget.soloEstaClase) {
        claseSeleccionada = clases.firstWhere(
          (cls) => cls.id.toString() == widget.clase["id"].toString(),
        );
      }
      cargando = false;
    });
  }

  Future<void> inscribir() async {
    if (alumnoSeleccionado == null || claseSeleccionada == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Seleccione alumno y clase')));
      return;
    }

    // -------------------------
    // VALIDACIÓN DE CUPO
    // -------------------------
    final clase = claseSeleccionada;

    if (clase == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: clase no válida')));
      return;
    }

    final inscriptos = await AlumnoClaseService.contarInscriptosEnClase(
      clase.id!,
    );
    final cupo = clase.cupo ?? 0;

    if (inscriptos >= cupo) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('La clase ya alcanzó su cupo máximo ($cupo)')),
      );
      return;
    }

    // -------------------------
    // VALIDACIÓN DE DOBLE INSCRIPCIÓN
    // -------------------------
    final yaInscripto = await AlumnoClaseService.alumnoYaInscripto(
      alumnoSeleccionado!.id!,
      claseSeleccionada!.id!,
    );

    if (yaInscripto) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('El alumno ya está inscripto en esta clase')),
      );
      return;
    }

    // -------------------------
    // INSCRIPCIÓN
    // -------------------------

    await ClasesService.inscribirAlumno(
      alumnoSeleccionado!.id!,
      claseSeleccionada!.id!,
    );

    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${alumnoSeleccionado!.nombre} inscrito en ${claseSeleccionada!.nombre}',
        ),
      ),
    );

    // ignore: use_build_context_synchronously
    Navigator.pop(context, true); // avisar a la pantalla anterior que cambió
  }

  @override
  Widget build(BuildContext context) {
    if (cargando) {
      return Scaffold(
        appBar: AppBar(title: Text('Inscribir alumno')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return GradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text('Inscribir alumno', style: TextStyle(
      fontFamily: "BarlowCondensed",
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButtonFormField<Alumno>(
              isExpanded: true,
              decoration: InputDecoration(labelText: 'Alumno'),
              items: alumnos.map((a) {
                return DropdownMenuItem(value: a, child: Text(a.nombre));
              }).toList(),
              initialValue: alumnoSeleccionado,
              onChanged: (v) => setState(() => alumnoSeleccionado = v),
            ),
            SizedBox(height: 12),

            /// ------------------------------
            /// 🔵 Selección de clase
            ///  - si viene desde alumnos_inscriptos → deshabilitado
            /// ------------------------------
            AbsorbPointer(
              absorbing: widget
                  .soloEstaClase, // 🔥 lo deshabilita si viene desde inscriptos
              child: DropdownButtonFormField<Clase>(
                decoration: InputDecoration(labelText: "Clase"),
                isExpanded: true,
                initialValue: claseSeleccionada,
                items: clases.map((c) {
                  return DropdownMenuItem(
                    value: c,
                    child: Text("${c.nombre} · ${c.horario ?? ''}"),
                  );
                }).toList(),
                onChanged: (v) => setState(() => claseSeleccionada = v),
              ),
            ),

            if (widget.soloEstaClase)
              Padding(
                padding: const EdgeInsets.only(top: 5),
                child: Text(
                  "Clase fijada automáticamente",
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ),

            SizedBox(height: 24),
            ElevatedButton(onPressed: inscribir, child: Text('Inscribir')),
          ],
        ),
      ),
    ),    
    ); // GradientBackground
  }
}
