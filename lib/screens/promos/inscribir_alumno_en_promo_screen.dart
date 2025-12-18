import 'package:flutter/material.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../services/promos_service.dart' ;
import '../../services/alumnos_service.dart';
import '../../models/promo_model.dart';
import '../../models/alumno_model.dart';

class InscribirAlumnoEnPromoScreen extends StatefulWidget {
  final Promo promo;

  const InscribirAlumnoEnPromoScreen({super.key, required this.promo});

  @override
  State<InscribirAlumnoEnPromoScreen> createState() =>
      _InscribirAlumnoEnPromoScreenState();
}

class _InscribirAlumnoEnPromoScreenState
    extends State<InscribirAlumnoEnPromoScreen> {
  List<Alumno> alumnos = [];
  bool cargando = false;
  String filtro = "";

  @override
  void initState() {
    super.initState();
    cargarAlumnos();
  }

  Future<void> cargarAlumnos() async {
    setState(() => cargando = true);

    final data = await AlumnosService.getAlumnos();

    // Filtrado local (si querés hacerlo desde servicio te lo preparo también)
    final filtrados = data.where((a) {
      final texto = filtro.toLowerCase();
      return a.nombre.toLowerCase().contains(texto) ||
             a.nombre.toString().contains(texto);
    }).toList();

    setState(() {
      alumnos = filtrados;
      cargando = false;
    });
  }

  Future<void> inscribirAlumno(int alumnoId) async {
    if (widget.promo.id == null) return;

    final existe =
        await PromoService.alumnoYaInscripto(alumnoId, widget.promo.id!);

    if (existe) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Este alumno ya está inscrito en esta promo.")),
      );
      return;
    }

    final ok = await PromoService.inscribirAlumno(
      alumnoId,
      widget.promo.id!,
    );

    if (ok == true) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Alumno inscrito correctamente.")),
      );
      // ignore: use_build_context_synchronously
      Navigator.pop(context, true);
    } else {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al inscribir alumno.")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
    child:Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
      title: Text("Inscribir alumno - ${widget.promo.nombre}",style: TextStyle(
      fontFamily: "BarlowCondensed",
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),),
      ),
      body: Column(
        children: [
          // 🔍 BUSCADOR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: const InputDecoration(
                labelText: "Buscar alumno",
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (text) {
                filtro = text;
                cargarAlumnos();
              },
            ),
          ),

          Expanded(
            child: cargando
                ? const Center(child: CircularProgressIndicator())
                : alumnos.isEmpty
                    ? const Center(child: Text("No se encontraron alumnos."))
                    : ListView.builder(
                        itemCount: alumnos.length,
                        itemBuilder: (_, i) {
                          final a = alumnos[i];
                          return ListTile(
                            title: Text(a.nombre),
                           
                            trailing: const Icon(Icons.add, color: Color.fromARGB(255, 39, 2, 247)),
                            onTap: a.id != null ? () => inscribirAlumno(a.id!) : null,
                          );
                        },
                      ),
          ),
        ],
      ),
    ),
    ); // GradientBackground
  }
}
