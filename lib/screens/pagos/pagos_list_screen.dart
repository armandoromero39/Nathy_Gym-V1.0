import 'package:flutter/material.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../database/app_database.dart';
import 'registrar_pago_screen.dart';

class PagosListScreen extends StatefulWidget {
  const PagosListScreen({super.key});

  @override
  State<PagosListScreen> createState() => _PagosListScreenState();
}

class _PagosListScreenState extends State<PagosListScreen> {
  List<Map<String, dynamic>> pagos = [];
  List<Map<String, dynamic>> pagosFiltrados = [];
  bool cargando = true;

  String filtro = "";

  @override
  void initState() {
    super.initState();
    cargarPagos();
  }

  Future<void> cargarPagos() async {
    final db = await AppDatabase.database;

    final data = await db.rawQuery("""
      SELECT pagos.*, alumnos.nombre AS alumno_nombre
      FROM pagos
      INNER JOIN alumnos ON alumnos.id = pagos.alumno_id
      ORDER BY fecha_pago DESC
    """);

    setState(() {
      pagos = data;
      aplicarFiltro();   // ← actualiza vista filtrada
      cargando = false;
    });
  }

  void aplicarFiltro() {
    final texto = filtro.toLowerCase();

    pagosFiltrados = pagos.where((pago) {
      final nombre = pago["alumno_nombre"]?.toString().toLowerCase() ?? "";
      return nombre.contains(texto);
    }).toList();

    setState(() {});
  }

  Future<void> eliminarPago(Map<String, dynamic> pago) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Eliminar Pago"),
        content: Text("¿Desea eliminar el pago de \$${pago['monto']}?"),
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
      await db.delete("pagos", where: "id = ?", whereArgs: [pago["id"]]);
      await cargarPagos();
      // ignore: use_build_context_synchronously
      Navigator.pop(context, true); // ← necesario para refrescar dashboard si corresponde
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: Text("Pagos", style: TextStyle(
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
                labelText: "Buscar por nombre",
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
            child: cargando
                ? Center(child: CircularProgressIndicator())
                : pagosFiltrados.isEmpty
                    ? Center(
                        child: Text(
                          "No hay pagos registrados",
                          style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                        ),
                      )
                    : ListView.builder(
                        itemCount: pagosFiltrados.length,
                        itemBuilder: (_, index) {
                          final pago = pagosFiltrados[index];

                          final fecha = DateTime.tryParse(pago['fecha_pago']);
                          final fechaFormateada = fecha != null
                              ? "${fecha.day}/${fecha.month}/${fecha.year}"
                              : "-";

                          return Card(
                            margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            child: ListTile(
                              title: Text(
                                "${pago['alumno_nombre']} - \$${pago['monto']}",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              subtitle: Text(
                                "Fecha: $fechaFormateada\n"
                                "Mes: ${pago['mes_correspondiente']} - Método: ${pago['metodo']}",
                              ),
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
                                              RegistrarPagoScreen(pago: pago),
                                        ),
                                      ).then((value) {
                                        if (value == true) {
                                          cargarPagos();
                                          // ignore: use_build_context_synchronously
                                          Navigator.pop(context, true);
                                        }
                                      });
                                    },
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => eliminarPago(pago),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => RegistrarPagoScreen()),
          ).then((value) {
            if (value == true) {
              cargarPagos();
              // ignore: use_build_context_synchronously
              Navigator.pop(context, true);
            }
          });
        },
      ),
    ),   
    ); // GradientBackground
  }
}
