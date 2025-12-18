import 'package:flutter/material.dart';
import 'package:nathy_gym/screens/clases/alumnos_inscriptos_screen.dart';
import 'package:nathy_gym/services/alumno_clase_service.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../database/app_database.dart';
import 'registrar_clase_screen.dart';

class ClasesListScreen extends StatefulWidget {
  const ClasesListScreen({super.key});

  @override
  State<ClasesListScreen> createState() => _ClasesListScreenState();
}

class _ClasesListScreenState extends State<ClasesListScreen> {
  List<Map<String, dynamic>> clases = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarClases();
  }

Future<void> cargarClases() async {

  final db = await AppDatabase.database;

  final data = await db.query("clases", orderBy: "nombre ASC");

  List<Map<String, dynamic>> clasesConInscriptos = [];

  for (final clase in data) {
    final claseEditable = Map<String, dynamic>.from(clase);

    final id = int.tryParse(claseEditable["id"].toString()) ?? 0;


    final count = await AlumnoClaseService.contarInscriptosEnClase(id);


    claseEditable["inscriptos"] = count;
    clasesConInscriptos.add(claseEditable);
  }

  setState(() {
    clases = clasesConInscriptos;
    cargando = false;
  });

}







  Future<void> eliminarClase(Map<String, dynamic> clase) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Eliminar Clase"),
        content: Text("¿Desea eliminar la clase '${clase['nombre']}'?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text("Cancelar"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Eliminar", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmar == true) {
      final db = await AppDatabase.database;

      // ⚠ Primero eliminamos inscripciones vinculadas
      await db.delete(
        "alumno_clase",
        where: "clase_id = ?",
        whereArgs: [clase['id']],
      );

      // Ahora eliminamos la clase
      await db.delete("clases", where: "id = ?", whereArgs: [clase['id']]);

      cargarClases();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text("Clases", style: TextStyle(
      fontFamily: "BarlowCondensed",
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),)),

      body: cargando
          ? Center(child: CircularProgressIndicator())
          : clases.isEmpty
          ? Center(
              child: Text(
                "No hay clases registradas",
                style: TextStyle(fontSize: 18, color: Colors.grey[600]),
              ),
            )
          : ListView.builder(
              itemCount: clases.length,
              itemBuilder: (_, index) {
                final clase = clases[index];

                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    title: Text(
                      clase['nombre'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "Horario: ${clase['horario']}\n"
                      "Cupo: ${clase['cupo']}\n"
                      "Inscriptos: ${clase['inscriptos']}",
                    ),

                    // 👇 AQUÍ va el onTap
                    onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AlumnosInscriptosScreen(clase: clase),
                            ),
                          ).then((value) {
                            // 👇 Si se inscribió alguien o se borró, refrescamos
                            if (value == true) {
                              cargarClases();
                            }
                          });
                        },

                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    RegistrarClaseScreen(clase: clase),
                              ),
                            ).then((value) {
                              if (value == true) cargarClases();
                            });
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => eliminarClase(clase),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => RegistrarClaseScreen()),
          ).then((value) {
            if (value == true) cargarClases();
          });
        },
      ),
    ),   
    ); // GradientBackground
  }
}
