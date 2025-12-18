import 'package:flutter/material.dart';
import 'package:nathy_gym/widgets/gradient_background.dart';
import '../../models/promo_model.dart';
import '../../services/promos_service.dart' ;

class PromoFormScreen extends StatefulWidget {
  final Promo? promo;   // 🔄 Ahora recibe un OBJETO Promo

  const PromoFormScreen({super.key, this.promo});

  @override
  State<PromoFormScreen> createState() => _PromoFormScreenState();
}

class _PromoFormScreenState extends State<PromoFormScreen> {
  final TextEditingController nombreCtrl = TextEditingController();
  final TextEditingController descripcionCtrl = TextEditingController();
  final TextEditingController precioCtrl = TextEditingController();
  final TextEditingController clasesCtrl = TextEditingController();
  final TextEditingController fechaInicioCtrl = TextEditingController();
  final TextEditingController fechaFinCtrl = TextEditingController();

  bool cargando = false;

  @override
  void initState() {
    super.initState();

    if (widget.promo != null) {
      nombreCtrl.text = widget.promo!.nombre;
      descripcionCtrl.text = widget.promo!.descripcion ?? "";
      precioCtrl.text = widget.promo!.precio.toString();
      clasesCtrl.text = widget.promo!.clasesIncluidas ?? "";
      fechaInicioCtrl.text = widget.promo!.fechaInicio ?? "";
      fechaFinCtrl.text = widget.promo!.fechaFin ?? "";
    }
  }

  Future<void> guardar() async {
    if (nombreCtrl.text.trim().isEmpty || precioCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Nombre y Precio son obligatorios")),
      );
      return;
    }

    setState(() => cargando = true);

    final promoObj = Promo(
      id: widget.promo?.id, // 🔄 Mantiene id si está editando
      nombre: nombreCtrl.text.trim(),
      descripcion: descripcionCtrl.text.trim(),
      precio: double.tryParse(precioCtrl.text.trim()) ?? 0,
      clasesIncluidas: clasesCtrl.text.trim(),
      fechaInicio: fechaInicioCtrl.text.trim(),
      fechaFin: fechaFinCtrl.text.trim(),
      activa: widget.promo?.activa ?? 1,
    );

    if (widget.promo == null) {
      await PromoService.insertPromo(promoObj);
    } else {
      await PromoService.updatePromo(promoObj);
    }

    setState(() => cargando = false);

    // ignore: use_build_context_synchronously
    Navigator.pop(context, true); // refresca lista
  }

  @override
  Widget build(BuildContext context) {
    return GradientBackground(
    child: Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
      title: Text(widget.promo == null ? "Nueva Promo" : "Editar Promo",style: TextStyle(
      fontFamily: "BarlowCondensed",
      fontSize: 24,
      fontWeight: FontWeight.bold,
    ),),
      ),
      body: cargando
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: "Nombre",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: descripcionCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: "Descripción",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: precioCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Precio",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: clasesCtrl,
                    decoration: const InputDecoration(
                      labelText: "Clases incluidas",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: fechaInicioCtrl,
                    decoration: const InputDecoration(
                      labelText: "Fecha inicio (opcional)",
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: fechaFinCtrl,
                    decoration: const InputDecoration(
                      labelText: "Fecha fin (opcional)",
                      border: OutlineInputBorder(),
                    ),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton.icon(
                    onPressed: guardar,
                    icon: const Icon(Icons.save),
                    label: const Text("Guardar"),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  ),
                ],
              ),
            ),
    ),    
    );
  }
}
