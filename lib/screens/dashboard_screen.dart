import 'package:flutter/material.dart';
import 'metro_screen.dart';

// Panel de control
class DashboardScreen extends StatefulWidget {
  final String sucursal;

  const DashboardScreen({super.key, required this.sucursal});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _metroController = TextEditingController();

  @override
  void dispose() {
    _metroController.dispose(); // Limpia el controlador al salir
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          title: const Text(
            'Panel de Control',
            style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
          ),
          iconTheme: const IconThemeData(color: Colors.black),
          actions: [
            IconButton(
              icon: const Icon(Icons.exit_to_app, color: Colors.red),
              onPressed: () {
                Navigator.pop(context);
              },
            )
          ],
          bottom: const TabBar(
            labelColor: Colors.blue, 
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.blue,
            tabs: [
              Tab(
                icon: Icon(Icons.grid_view),
                text: 'Inventario General',
              ),
              Tab(
                icon: Icon(Icons.sync),
                text: 'Inventario Cíclico',
              ),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Vista 1: Inventario General
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 500),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Tarjeta de Sucursal
                      Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE0F2F1), 
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const CircleAvatar(
                              backgroundColor: Color(0xFF00796B),
                              child: Icon(Icons.store, color: Colors.white),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Sucursal: ${widget.sucursal}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const Text(
                                    'Operario(a): SuperAdmin | N° Local: 1',
                                    style: TextStyle(
                                      color: Colors.black54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(height: 32),
                      
                      const Text(
                        'Digita el sector o metro de conteo libre:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      
                      // Input de Metro
                      TextFormField(
                        controller: _metroController, 
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.numbers, color: Colors.blue),
                          labelText: 'Número de Metro / Pasillo',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                      ),
                      
                      const Spacer(),
                      
                      // Botón Comenzar Inventario
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[300], 
                          foregroundColor: Colors.grey[600],
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        onPressed: () {
                          // Verifica que el campo no esté vacío
                          if (_metroController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Por favor, ingresa un número de metro.'),
                                backgroundColor: Colors.red,
                              ),
                            );
                            return; // Detiene la ejecución si está vacío
                          }

                          // Captura el metro dinámico
                          final metroIngresado = _metroController.text.trim();

                          // Mostrar diálogo de confirmación
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16.0),
                                ),
                                title: const Row(
                                  children: [
                                    Icon(Icons.warning_amber_rounded, color: Colors.blue),
                                    SizedBox(width: 8),
                                    Text('¿Iniciar Inventario?'),
                                  ],
                                ),
                                // Muestra el número dinámico en el modal
                                content: Text('¿Está seguro de comenzar el conteo libre en el Metro N° $metroIngresado?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
                                  ),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.blue,
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8.0),
                                      ),
                                    ),
                                    onPressed: () {
                                      Navigator.pop(context); // Cierra el modal
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          // Pasa numero a la pantalla
                                          builder: (context) => MetroScreen(numeroMetro: metroIngresado),
                                        ),
                                      );
                                    },
                                    child: const Text('Comenzar'),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                        icon: const Icon(Icons.play_arrow),
                        label: const Text(
                          'Comenzar Inventario General',
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),
            
            // Vista 2: Inventario Cíclico
            const Center(
              child: Text('Pantalla de Inventario Cíclico en construcción'),
            ),
          ],
        ),
      ),
    );
  }
}
