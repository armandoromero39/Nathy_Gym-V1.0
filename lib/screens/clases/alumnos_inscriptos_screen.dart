import 'package:flutter/material.dart';
import 'package:nathy_gym/screens/clases/inscribir_alumno_screen.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../services/alumno_clase_service.dart';

class AlumnosInscriptosScreen extends StatefulWidget {
  final Map<String, dynamic> clase;

  const AlumnosInscriptosScreen({super.key, required this.clase});

  @override
  State<AlumnosInscriptosScreen> createState() =>
      _AlumnosInscriptosScreenState();
}

class _AlumnosInscriptosScreenState extends State<AlumnosInscriptosScreen> {
  List<Map<String, dynamic>> inscriptos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarInscriptos();
  }

  Future<void> cargarInscriptos() async {
    final data = await AlumnoClaseService.getAlumnosPorClase(
      widget.clase['id'],
    );

    setState(() {
      inscriptos = data;
      cargando = false;
    });
  }

  Future<void> eliminarAlumno(int alumnoClaseId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Eliminar inscripción"),
        content: const Text("¿Seguro desea eliminar este alumno de la clase?"),
        actions: [
          TextButton(
            child: const Text("Cancelar"),
            onPressed: () => Navigator.pop(context, false),
          ),
          TextButton(
            child: const Text("Eliminar", style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(context, true),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      await AlumnoClaseService.eliminarInscripcion(alumnoClaseId);
      cargarInscriptos(); // refrescar pantalla
      // ignore: use_build_context_synchronously
      Navigator.pop(context, true); // avisar a la lista de clases
    }
  }

  String formatearFecha(String? isoDate) {
    if (isoDate == null) return "-";

    final date = DateTime.parse(isoDate).toLocal();

    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          "Inscriptos en ${widget.clase['nombre']}",
          style: TextStyle(
            fontFamily: "BarlowCondensed",
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : inscriptos.isEmpty
          ? const Center(
              child: Text(
                "No hay alumnos inscriptos",
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: inscriptos.length,
              itemBuilder: (_, index) {
                final alumno = inscriptos[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    title: Text(alumno['nombre']),
                    subtitle: Text(
                      "Fecha de Inscripción: ${formatearFecha(alumno['fecha_inscripcion'])}",
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.remove_circle, color: Colors.red),
                      onPressed: () => eliminarAlumno(alumno['id']),
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.person_add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => InscribirAlumnoScreen(
                clase: widget.clase, // 👈 enviamos el id de la clase
                soloEstaClase: true,
              ),
            ),
          ).then((value) {
            if (value == true) {
              cargarInscriptos(); // 👈 refrescar la lista al volver
              // ignore: use_build_context_synchronously
              Navigator.pop(context, true); // avisar a la lista de clases
            }
          });
        },
      ),
    ),    
    ); // GradientBackground
  }
}
