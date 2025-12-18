import 'package:flutter/material.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../database/app_database.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class PagosVencidosScreen extends StatefulWidget {
  const PagosVencidosScreen({super.key});

  @override
  State<PagosVencidosScreen> createState() => _PagosVencidosScreenState();
}

class _PagosVencidosScreenState extends State<PagosVencidosScreen> {
  List<Map<String, dynamic>> vencidos = [];
  bool cargando = true;

  /// Mapa para manejar selección: {alumno_id: true/false}
  Map<int, bool> seleccionados = {};

  final String mensajeWhatsApp =
      "Hola! Te recordamos desde NathyGym que tu pago está vencido. "
      "Por favor regularizá cuando puedas. ¡Gracias!";

  @override
  void initState() {
    super.initState();
    cargarPagosVencidos();
  }

  Future<void> cargarPagosVencidos() async {
    final db = await AppDatabase.database;

    final data = await db.rawQuery("""
      SELECT a.id AS alumno_id, a.nombre, a.telefono,
             p.monto, p.fecha_pago
      FROM alumnos a
      LEFT JOIN pagos p ON p.id = (
          SELECT id FROM pagos
          WHERE alumno_id = a.id
          ORDER BY fecha_pago DESC
          LIMIT 1
      )
      WHERE a.activo = 1
    """);

    final hoy = DateTime.now();
    List<Map<String, dynamic>> listaFinal = [];

    for (var item in data) {
      if (item["fecha_pago"] == null) {
        listaFinal.add({
          "alumno_id": item["alumno_id"],
          "nombre": item["nombre"],
          "telefono": item["telefono"],
          "monto": "-",
          "fecha_pago": "Nunca pagó",
        });
        continue;
      }

      final fechaPago = DateTime.tryParse(item["fecha_pago"].toString());
      if (fechaPago == null) continue;

      final diferencia = hoy.difference(fechaPago).inDays;

      if (diferencia > 30) {
        listaFinal.add({
          "alumno_id": item["alumno_id"],
          "nombre": item["nombre"],
          "telefono": item["telefono"],
          "monto": item["monto"],
          "fecha_pago":
              "${fechaPago.day}/${fechaPago.month}/${fechaPago.year}",
        });
      }
    }

    /// Inicializar selección
    seleccionados = {
      for (var v in listaFinal) v["alumno_id"] as int: false,
    };

    setState(() {
      vencidos = listaFinal;
      cargando = false;
    });
  }

  /// Abrir WhatsApp para un número
  Future<void> enviarWhatsApp(String telefono) async {
    final url =
        "https://wa.me/$telefono?text=${Uri.encodeComponent(mensajeWhatsApp)}";

    if (!await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)) {
      // ignore: use_build_context_synchronously
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No se pudo abrir WhatsApp")),
      );
    }
  }

  /// Enviar a seleccionados
  void enviarSeleccionados() {
    final lista = vencidos.where((v) {
      return seleccionados[v["alumno_id"]] == true &&
          v["telefono"] != null &&
          v["telefono"].toString().isNotEmpty;
    }).toList();

    if (lista.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No seleccionaste ningún alumno.")),
      );
      return;
    }

    for (var v in lista) {
      enviarWhatsApp(v["telefono"].toString());
    }
  }

  /// Enviar a todos
  void enviarMasivo() {
    for (var v in vencidos) {
      if (v["telefono"] != null && v["telefono"].toString().isNotEmpty) {
        enviarWhatsApp(v["telefono"].toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
      title: const Text("Pagos Vencidos",style: TextStyle(
      fontFamily: "BarlowCondensed",
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),),
        actions: [
          IconButton(
            icon: const Icon(Icons.send),
            tooltip: "Enviar a seleccionados",
            onPressed: enviarSeleccionados,
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: enviarMasivo,
        icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.green),
        label: const Text("Enviar a todos"),
      ),

      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : vencidos.isEmpty
              ? const Center(
                  child: Text(
                    "No hay pagos vencidos",
                    style: TextStyle(fontSize: 18),
                  ),
                )
              : ListView.builder(
                  itemCount: vencidos.length,
                  itemBuilder: (_, index) {
                    final v = vencidos[index];
                    final id = v["alumno_id"];

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: Checkbox(
                          value: seleccionados[id],
                          onChanged: (valor) {
                            setState(() {
                              seleccionados[id] = valor!;
                            });
                          },
                        ),
                        title: Text(v["nombre"],
                            style:
                                const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(
                          "Último pago: ${v["fecha_pago"]}\nMonto: \$${v["monto"]}",
                        ),
                        trailing: IconButton(
                          icon: const FaIcon(FontAwesomeIcons.whatsapp, color: Colors.green),
                          onPressed: () {
                            if (v["telefono"] == null ||
                                v["telefono"].toString().isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    content: Text("El alumno no tiene número registrado.")),
                              );
                              return;
                            }
                            enviarWhatsApp(v["telefono"].toString());
                          },
                        ),
                      ),
                    );
                  },
                ),
    ),    
    );
  }
}
