import 'package:flutter/material.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../services/promos_service.dart';
import 'alumnos_inscriptos_promo_screen.dart';
import 'promo_form_screen.dart';

class PromosListScreen extends StatefulWidget {
  const PromosListScreen({super.key});

  @override
  State<PromosListScreen> createState() => _PromosListScreenState();
}

class _PromosListScreenState extends State<PromosListScreen> {
  List<dynamic> promos = [];
  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarPromos();
  }

  Future<void> cargarPromos() async {
    final data = await PromoService.getPromos();
    setState(() {
      promos = data;
      cargando = false;
    });
  }

  Future<void> eliminarPromo(int id) async {
    await PromoService.deletePromo(id);
    cargarPromos();
    // ignore: use_build_context_synchronously
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Promo eliminada")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(title: const Text("Promos",style: TextStyle(
      fontFamily: "BarlowCondensed",
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),)),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : promos.isEmpty
              ? const Center(child: Text("No hay promociones cargadas"))
              : ListView.builder(
                  itemCount: promos.length,
                  itemBuilder: (context, index) {
                    final promo = promos[index]; // objeto Promo

                    return Card(
                      margin: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      child: ListTile(
                        title: Text(
                          promo.nombre,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          promo.descripcion ?? "",
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),

                        // 👉 al tocar ingresamos a alumnos inscriptos
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AlumnosInscriptosPromoScreen(
                                promo: promo,
                              ),
                            ),
                          ).then((value) {
                            if (value == true) cargarPromos();
                          });
                        },

                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // ✏️ EDITAR
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () async {
                                final result = await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PromoFormScreen(promo: promo),
                                  ),
                                );
                                if (result == true) cargarPromos();
                              },
                            ),

                            // 🗑️ ELIMINAR
                            IconButton(
                              icon:
                                  const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (_) => AlertDialog(
                                    title: const Text("Eliminar promo"),
                                    content: Text(
                                        "¿Seguro que deseas eliminar '${promo.nombre}'?"),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(context),
                                        child: const Text("Cancelar"),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(context);
                                          eliminarPromo(promo.id);
                                        },
                                        child: const Text("Eliminar"),
                                      )
                                    ],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),

      // ➕ FAB PARA CREAR NUEVA PROMO
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const PromoFormScreen(
                promo: null,
              ),
            ),
          );

          if (result == true) cargarPromos();
        },
      ),
    ),
    ); // GradientBackground
  }
}
