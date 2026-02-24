// lib/Presentation/auth/ingreso.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:tiendaapp/Services/user_session.dart';
import 'package:tiendaapp/Services/sucursal_service.dart';
import 'package:tiendaapp/Services/ventas_service.dart';
import 'package:tiendaapp/Presentation/stock/vista_stock.dart';
import 'selector_sucursal.dart';

class Bienvenida extends StatefulWidget {
  const Bienvenida({super.key});

  @override
  State<Bienvenida> createState() => _BienvenidaState();
}

class _BienvenidaState extends State<Bienvenida> {
  @override
  void initState() {
    super.initState();
    _cargarSucursalPorDefault();
  }

  Future<void> _cargarSucursalPorDefault() async {
    if (UserSession.sucursalSeleccionada != null) return;

    try {
      final sucursales = await SucursalService.obtenerSucursales();

      if (sucursales.isNotEmpty) {
        await UserSession.setSucursal(sucursales.first);
        if (mounted) setState(() {});
      }
    } catch (e) {
      debugPrint("ERROR CARGANDO SUCURSAL DEFAULT: $e");
    }
  }

  DateTime fechaSeleccionada = DateTime.now();
  Future<Map<String, dynamic>>? _ventas;

  Future<void> _showVentasDialog() async {
    final sucursal = UserSession.sucursalSeleccionada;
    if (sucursal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Seleccione una sucursal primero')),
      );
      return;
    }

    DateTime selectedDate = DateTime.now();
    double total = 0;
    bool loading = true;
    Timer? timer;

    Future<void> loadData(void Function(void Function()) setState) async {
      setState(() => loading = true);
      try {
        final ventas = await VentasService.obtenerVentasPorFecha(
          sucursal.id,
          selectedDate,
        );
        final suma = ventas.fold<double>(0, (prev, v) => prev + v.total);
        setState(() => total = suma);
      } catch (e) {
        setState(() => total = 0);
      } finally {
        setState(() => loading = false);
      }
    }

    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            // start loading and periodic refresh when dialog opens
            if (timer == null) {
              loadData(setState);
              // si la fecha es hoy, refrescar en vivo cada 5s
              if (DateTime.now().difference(selectedDate).inDays == 0) {
                timer = Timer.periodic(
                  const Duration(seconds: 5),
                  (_) => loadData(setState),
                );
              }
            }

            return AlertDialog(
              title: const Text('Ventas por Fecha'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${selectedDate.year}-${selectedDate.month.toString().padLeft(2, '0')}-${selectedDate.day.toString().padLeft(2, '0')}',
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: selectedDate,
                            firstDate: DateTime(2000),
                            lastDate: DateTime.now(),
                          );
                          if (picked != null) {
                            // cancelar refresh anterior y recargar para la nueva fecha
                            timer?.cancel();
                            timer = null;
                            selectedDate = picked;
                            loadData(setState);
                            if (DateTime.now()
                                    .difference(selectedDate)
                                    .inDays ==
                                0) {
                              timer = Timer.periodic(
                                const Duration(seconds: 5),
                                (_) => loadData(setState),
                              );
                            }
                          }
                        },
                        child: const Text('Seleccionar fecha'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (loading)
                    const CircularProgressIndicator()
                  else
                    Text(
                      'Total: Bs ${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    timer?.cancel();
                    Navigator.of(context).pop();
                  },
                  child: const Text('Cerrar'),
                ),
              ],
            );
          },
        );
      },
    );

    timer?.cancel();
  }

  @override
  Widget build(BuildContext context) {
    final user = UserSession.user;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel de Control'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              UserSession.clear();
              Navigator.pushReplacementNamed(context, "/login");
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 👤 Usuario
              if (user != null)
                Text(
                  'Hola ${user.nombre} (${user.role})',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

              const SizedBox(height: 20),

              // 🏢 Sucursal Seleccionada
              Card(
                color: Colors.blue.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sucursal:',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const SizedBox(height: 4),
                      UserSession.sucursalSeleccionada != null
                          ? Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  UserSession.sucursalSeleccionada!.nombre,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  UserSession.sucursalSeleccionada!.ciudad,
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            )
                          : const Text(
                              'No hay sucursal seleccionada',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey,
                              ),
                            ),
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.store),
                          label: const Text('Cambiar Sucursal'),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => SelectorSucursal(
                                  onSucursalSeleccionada: (sucursal) async {
                                    await UserSession.setSucursal(sucursal);
                                    if (mounted) setState(() {});
                                    // Aquí puedes recargar datos si es necesario
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Sucursal: ${sucursal.nombre}',
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                children: [
                  DashboardCard(
                    title: 'Ventas Hoy',
                    value: 'Bs 0',
                    icon: Icons.attach_money,
                    color: Colors.green,
                    onTap: () => _showVentasDialog(),
                  ),
                  const DashboardCard(
                    title: 'Stock Bajo',
                    value: '0',
                    icon: Icons.warning,
                    color: Colors.orange,
                  ),
                  const DashboardCard(
                    title: 'Cajas Abiertas',
                    value: '0',
                    icon: Icons.store,
                    color: Colors.blue,
                  ),
                  const DashboardCard(
                    title: 'Cajas Cerradas',
                    value: '0',
                    icon: Icons.lock,
                    color: Colors.grey,
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // 📌 Navegación
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  MenuButton(
                    title: 'Ventas',
                    icon: Icons.show_chart,
                    onTap: () {
                      // Navigator.pushNamed(context, "/ventas");
                    },
                  ),

                  MenuButton(
                    title: 'Cajas',
                    icon: Icons.account_balance_wallet,
                    onTap: () {
                      // Navigator.pushNamed(context, "/cajas");
                    },
                  ),

                  MenuButton(
                    title: 'Stock',
                    icon: Icons.inventory,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const VistaStock()),
                      );
                    },
                  ),

                  MenuButton(
                    title: 'Alertas',
                    icon: Icons.notifications,
                    onTap: () {
                      // Navigator.pushNamed(context, "/alertas");
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DashboardCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const DashboardCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 32),
            const Spacer(),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(title),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////////

class MenuButton extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const MenuButton({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 36, color: Colors.blue),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
