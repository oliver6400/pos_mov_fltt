import 'package:flutter/material.dart';
import 'package:tiendaapp/Entities/sucursal.dart';
import 'package:tiendaapp/Services/sucursal_service.dart';
import 'package:tiendaapp/Services/user_session.dart';

class SelectorSucursal extends StatefulWidget {
  final Function(Sucursal) onSucursalSeleccionada;

  const SelectorSucursal({super.key, required this.onSucursalSeleccionada});

  @override
  State<SelectorSucursal> createState() => _SelectorSucursalState();
}

class _SelectorSucursalState extends State<SelectorSucursal> {
  late Future<List<Sucursal>> _sucursales;

  @override
  void initState() {
    super.initState();
    _sucursales = SucursalService.obtenerSucursales();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Sucursal>>(
      future: _sucursales,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error, size: 50, color: Colors.red),
                const SizedBox(height: 16),
                Text('Error: ${snapshot.error}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _sucursales = SucursalService.obtenerSucursales();
                    });
                  },
                  child: const Text('Reintentar'),
                ),
              ],
            ),
          );
        }

        final sucursales = snapshot.data ?? [];

        if (sucursales.isEmpty) {
          return const Center(child: Text('No hay sucursales disponibles'));
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Seleccionar Sucursal')),
          body: ListView.builder(
            itemCount: sucursales.length,
            itemBuilder: (context, index) {
              final sucursal = sucursales[index];
              final esSeleccionada =
                  UserSession.sucursalSeleccionada?.id == sucursal.id;

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: ListTile(
                  leading: Icon(
                    Icons.store,
                    color: esSeleccionada ? Colors.blue : Colors.grey,
                  ),
                  title: Text(
                    sucursal.nombre,
                    style: TextStyle(
                      fontWeight: esSeleccionada
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        sucursal.direccion,
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        sucursal.ciudad,
                        style: const TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                  trailing: esSeleccionada
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : null,
                  onTap: () async {
                    await UserSession.setSucursal(sucursal);
                    widget.onSucursalSeleccionada(sucursal);
                    if (context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }
}
