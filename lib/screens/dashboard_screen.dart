import 'package:flutter/material.dart';
import 'package:nathy_gym/screens/clases/inscribir_alumno_screen.dart';
import 'package:nathy_gym/screens/pagos/pagos_list_screen.dart';
import 'package:nathy_gym/screens/pagos/pagos_vencidos_screen.dart';
import '../dao/dashboard_dao.dart';
import '../screens/alumnos/alumnos_list_screen.dart';
import '../screens/clases/clases_list_screen.dart';

// 👉🏻 AGREGADO
import '../services/clases_service.dart';
import '../models/clase_model.dart';
import '../screens/promos/promos_list_screen.dart';

// 👉🏻 IMPORTANTE: USAMOS TU WIDGET DE FONDO
import '../widgets/backgound_container.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int alumnosActivos = 0;
  double ingresosMes = 0;
  int pagosVencidos = 0;

  // 👉🏻 NUEVO: clases del día
  List<Clase> clasesHoy = [];

  bool cargando = true;

  @override
  void initState() {
    super.initState();
    cargarDatos();
  }

  Future<void> cargarDatos() async {
    final activos = await DashboardDao.getTotalAlumnosActivos();
    final ingresos = await DashboardDao.getIngresosDelMes();
    final vencidos = await DashboardDao.getAlumnosConPagosVencidos();
    final clases = await ClasesService.getClasesDelDia();

    setState(() {
      alumnosActivos = activos;
      ingresosMes = ingresos;
      pagosVencidos = vencidos;
      clasesHoy = clases;
      cargando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ------------------------------
      // SIN CAMBIOS EN APPBAR
      // ------------------------------
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.blue,
        elevation: 0,
        title: const Text(""),
        toolbarHeight: 1,
      ),

      // --------------------------------------------------
      // 🚀 APLICAMOS TU BackgroundContainer AQUÍ
      // --------------------------------------------------
      body: BackgroundContainer(
        child: cargando
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ------------------------------------------
                    // ENCABEZADO CON LOGO
                    // ------------------------------------------
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 193, 221, 245)
                            // ignore: deprecated_member_use
                            .withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            height: 150,
                            child: Image.asset(
                              "assets/images/logo-nathygym.png",
                              fit: BoxFit.contain,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 25),

                    // ------------------------------------------
                    // TITULO: RESUMEN
                    // ------------------------------------------
                    const Text(
                      "Resumen",
                      style: TextStyle(
                        fontFamily: "BarlowCondensed",
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    metricCard(
                      icon: Icons.people,
                      label: "Alumnos activos",
                      value: alumnosActivos.toString(),
                      color: Colors.green,
                    ),
                    metricCard(
                      icon: Icons.attach_money,
                      label: "Ingresos del mes",
                      value: "\$${ingresosMes.toStringAsFixed(2)}",
                      color: Colors.blue,
                    ),
                    metricCard(
                      icon: Icons.warning,
                      label: "Pagos vencidos",
                      value: pagosVencidos.toString(),
                      color: Colors.red,
                    ),

                    const SizedBox(height: 20),

                    // ------------------------------------------
                    // ACCESOS RÁPIDOS
                    // ------------------------------------------
                    const Text(
                      "Accesos rápidos",
                      style: TextStyle(
                        fontFamily: "BarlowCondensed",
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Center(
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          actionButton(Icons.people, "Ver alumnos", () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AlumnosListScreen(),
                              ),
                            ).then((value) {
                              if (value == true) cargarDatos();
                            });
                          }),

                          actionButton(Icons.attach_money, "Ver Pagos",
                              () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PagosListScreen(),
                              ),
                            );
                            if (result == true) cargarDatos();
                          }),

                          actionButton(Icons.school, "Clases", () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ClasesListScreen(),
                              ),
                            );
                            if (result == true) cargarDatos();
                          }),

                          actionButton(Icons.person_add, "Inscribir", () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    InscribirAlumnoScreen(clase: {}),
                              ),
                            );
                            if (result == true) cargarDatos();
                          }),

                          actionButton(Icons.local_offer, "Promos", () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PromosListScreen(),
                              ),
                            );
                            if (result == true) cargarDatos();
                          }),

                          actionButton(Icons.warning, "Pagos vencidos",
                              () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => PagosVencidosScreen(),
                              ),
                            );
                            if (result == true) cargarDatos();
                          }),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      "Hoy",
                      style: TextStyle(
                        fontFamily: "BarlowCondensed",
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 10),

                    clasesDeHoyWidget(),
                  ],
                ),
              ),
      ),
    );
  }

  // ---------- WIDGET MÉTRICAS ----------
  Widget metricCard({
    required IconData icon,
    required String label,
    required String value,
    Color color = Colors.blue,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              // ignore: deprecated_member_use
              backgroundColor: color.withOpacity(0.2),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------- BOTONES ACCESO RÁPIDO ----------
  Widget actionButton(IconData icon, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        height: 120,
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.blue.shade200),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: Colors.blue),
            const SizedBox(height: 8),
            Text(title),
          ],
        ),
      ),
    );
  }

  // ---------- CLASES DEL DÍA ----------
  Widget clasesDeHoyWidget() {
    if (clasesHoy.isEmpty) {
      return Card(
        color: Colors.orange.shade50,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: const ListTile(
          leading: Icon(Icons.calendar_today, color: Colors.orange),
          title: Text("Hoy no hay clases programadas"),
        ),
      );
    }

    return Column(
      children: clasesHoy.map((clase) {
        return Card(
          color: Colors.orange.shade50,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: const Icon(Icons.fitness_center, color: Colors.orange),
            title: Text(clase.nombre),
            subtitle: Text("Horario: ${clase.horario}"),
          ),
        );
      }).toList(),
    );
  }
}
