import 'package:flutter/material.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../database/app_database.dart';
import '../../models/alumno_model.dart';
import 'alumnos_form_screen.dart';

class AlumnosListScreen extends StatefulWidget {
  const AlumnosListScreen({super.key});

  @override
  State<AlumnosListScreen> createState() => _AlumnosListScreenState();
}

class _AlumnosListScreenState extends State<AlumnosListScreen> {
  List<Alumno> alumnos = [];
  List<Alumno> alumnosFiltrados = [];
  String filtro = "";

  @override
  void initState() {
    super.initState();
    cargarAlumnos();
  }

  Future<void> cargarAlumnos() async {
    final db = await AppDatabase.database;

    final data = await db.query('alumnos', orderBy: 'nombre ASC');

    final lista = data.map((e) => Alumno.fromMap(e)).toList();

    setState(() {
      alumnos = lista;
      aplicarFiltro();
    });
  }

  void aplicarFiltro() {
    final texto = filtro.toLowerCase();

    setState(() {
      alumnosFiltrados = alumnos.where((a) {
        return a.nombre.toLowerCase().contains(texto) ||
            (a.email ?? "").toLowerCase().contains(texto);
      }).toList();
    });
  }

  void confirmarEliminacion(Alumno alumno) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Eliminar alumno"),
        content: Text("¿Seguro que deseas eliminar a ${alumno.nombre}?"),
        actions: [
          TextButton(
            child: Text("Cancelar"),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: Text("Eliminar", style: TextStyle(color: Colors.red)),
            onPressed: () async {
              final db = await AppDatabase.database;

              await db.delete(
                'alumnos',
                where: 'id = ?',
                whereArgs: [alumno.id],
              );

              // ignore: use_build_context_synchronously
              Navigator.pop(context); 
              await cargarAlumnos(); 

              // ignore: use_build_context_synchronously
              Navigator.pop(context, true);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text("Alumnos", style: TextStyle(
      fontFamily: "BarlowCondensed",
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),)),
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
                aplicarFiltro();
              },
            ),
          ),

          Expanded(
            child: alumnosFiltrados.isEmpty
                ? Center(child: Text("No se encontraron alumnos"))
                : ListView.builder(
                    itemCount: alumnosFiltrados.length,
                    itemBuilder: (context, index) {
                      final alumno = alumnosFiltrados[index];
                      bool esActivo = alumno.activo == 1;

                      return ListTile(
                        tileColor: esActivo
                            ? Colors.transparent
                            : const Color.fromARGB(255, 148, 142, 142),
                        title: Text(alumno.nombre),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(alumno.email ?? ""),
                            if (!esActivo)
                              Padding(
                                padding: const EdgeInsets.only(top: 4.0),
                                child: Text(
                                  "● ALUMNO INACTIVO",
                                  style: TextStyle(
                                    color: Colors.red[800],
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(Icons.edit),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AlumnosFormScreen(alumno: alumno),
                                  ),
                                );

                                await cargarAlumnos();

                                if (result == true) {
                                  // ignore: use_build_context_synchronously
                                  Navigator.pop(context, true);
                                }
                              },
                            ),
                            IconButton(
                              icon: Icon(Icons.delete, color: Colors.red),
                              onPressed: () => confirmarEliminacion(alumno),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AlumnosFormScreen()),
          );

          await cargarAlumnos();

          if (result == true) {
            // ignore: use_build_context_synchronously
            Navigator.pop(context, true);
          }
        },
      ),
    ),
    ); // GradientBackground
  }
}
