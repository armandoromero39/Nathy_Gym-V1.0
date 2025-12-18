import 'package:flutter/material.dart';
import 'package:nathy_gym/screens/promos/inscribir_alumno_en_promo_screen.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../models/promo_model.dart';
import '../../services/promos_service.dart';

class AlumnosInscriptosPromoScreen extends StatefulWidget {
  final Promo promo; // <--- AHORA RECIBE Promo

  const AlumnosInscriptosPromoScreen({super.key, required this.promo});

  @override
  State<AlumnosInscriptosPromoScreen> createState() =>
      _AlumnosInscriptosPromoScreenState();
}

class _AlumnosInscriptosPromoScreenState
    extends State<AlumnosInscriptosPromoScreen> {
  List<Map<String, dynamic>> alumnos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarInscriptos();
  }

  Future<void> cargarInscriptos() async {
    setState(() => cargando = true);

    final data = await PromoService.getAlumnosInscriptos(widget.promo.id!);

    setState(() {
      alumnos = data;
      cargando = false;
    });
  }

  Future<void> irAInscribirAlumno() async {
    final resultado = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => InscribirAlumnoEnPromoScreen(promo: widget.promo),
      ),
    );

    if (resultado == true) {
      cargarInscriptos(); // 🔄 refresca automáticamente
    }
  }

  Future<void> eliminarInscripcion(int inscripcionId) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Confirmar"),
        content: const Text("¿Seguro que deseas eliminar esta inscripción?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancelar"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Eliminar"),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    await PromoService.eliminarInscripcion(inscripcionId);
    cargarInscriptos();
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
          "Inscriptos - ${widget.promo.nombre}",
          style: TextStyle(
            fontFamily: "BarlowCondensed",
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: irAInscribirAlumno,
        child: const Icon(Icons.person_add),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : alumnos.isEmpty
          ? const Center(
              child: Text("No hay alumnos inscriptos en esta promo."),
            )
          : ListView.builder(
              itemCount: alumnos.length,
              itemBuilder: (_, index) {
                final alumno = alumnos[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: ListTile(
                    title: Text("${alumno['nombre']}"),
                    subtitle: Text(
                      "Fecha de Inscripción: ${formatearFecha(alumno['fecha_inscripcion'])}",
                    ),

                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => eliminarInscripcion(
                        (alumno["id"] is int)
                            ? alumno["id"]
                            : int.tryParse(alumno["id"].toString()) ?? 0,
                      ),
                    ),
                  ),
                );
              },
            ),
    ),    
    );
  }
}
