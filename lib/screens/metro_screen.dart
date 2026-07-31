import 'package:flutter/material.dart';

// Pantalla de escaneo
class MetroScreen extends StatefulWidget {
  final String numeroMetro;

  const MetroScreen({super.key, required this.numeroMetro});

  @override
  State<MetroScreen> createState() => _MetroScreenState();
}

class _MetroScreenState extends State<MetroScreen> {
  // Lista temporal para almacenar los productos escaneados
  List<Map<String, dynamic>> productosEscaneados = [];

  // Funciones de los Modales
  void _mostrarDialogoIngresoManual(BuildContext context) {
    final TextEditingController skuController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: const Row(
            children: [
              Icon(Icons.keyboard, color: Colors.blue),
              SizedBox(width: 8),
              Text('Ingreso Manual'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min, // Para que el modal no ocupe toda la pantalla
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Digita el código de barras o SKU:'),
              const SizedBox(height: 12),
              TextFormField(
                controller: skuController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: 'Ej: 780123456789',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              ),
            ],
          ),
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
                Navigator.pop(context); // Cierra el modal actual
                if (skuController.text.isNotEmpty) {
                  // Abre el siguiente modal pasándole el SKU digitado
                  _mostrarDialogoCantidadFisica(context, skuController.text);
                }
              },
              child: const Text('Buscar'),
            ),
          ],
        );
      },
    );
  }

  void _mostrarDialogoCantidadFisica(BuildContext context, String sku) {
    final TextEditingController cantidadController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: const Text('Control de Inventario', style: TextStyle(fontWeight: FontWeight.bold)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Código SKU: $sku', style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 16),
              // Tarjeta simulando el producto encontrado
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD), 
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PRUEBA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    SizedBox(height: 4),
                    Text('Formato: Caja', style: TextStyle(color: Colors.blue, fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              const Text('Digita la Cantidad Física:'),
              const SizedBox(height: 8),
              TextFormField(
                controller: cantidadController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: 'Ingresa cantidad (ej: 1.5)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            SizedBox(
              width: double.infinity, 
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                ),
                onPressed: () {
                  if (cantidadController.text.isNotEmpty) {
                    // Guardamos el registro en la lista temporal
                    setState(() {
                      productosEscaneados.add({
                        'sku': sku,
                        'nombre': 'PRUEBA', // Producto simulado
                        'cantidad': cantidadController.text,
                        // Hora actual para el registro
                        'hora': '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}:${DateTime.now().second.toString().padLeft(2, '0')}'
                      });
                    });
                    Navigator.pop(context); // Cierra el modal
                  }
                },
                child: const Text('Agregar al Inventario'),
              ),
            ),
          ],
        );
      },
    );
  }

  void _mostrarDialogoSincronizar(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.0),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.green),
              SizedBox(width: 8),
              Text('¿Sincronizar Metro?'),
            ],
          ),
          content: Text(
            'Se consolidarán los ${productosEscaneados.length} productos registrados en el Metro N° ${widget.numeroMetro}.'
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Revisar Más', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF388E3C), 
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onPressed: () {
                Navigator.pop(context); // Cierra el modal de sincronización
                
                // Limpia la memoria tras el envío exitoso
                setState(() {
                  productosEscaneados.clear();
                });
                
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sincronización exitosa. Metro cerrado.'),
                    backgroundColor: Colors.green,
                  ),
                );
                
                Navigator.pop(context); // Devuelve al usuario al Dashboard
              },
              child: const Text('Confirmar y Enviar'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Metro N° ${widget.numeroMetro}',
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Zona superior oscura (Simulador de Escáner)
          Container(
            color: const Color(0xFF1E2429), 
            height: 250,
            width: double.infinity,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Botón de ingreso manual (Icono Teclado)
                Positioned(
                  top: 16,
                  left: 16,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black45,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.keyboard, color: Colors.white),
                      onPressed: () {
                        _mostrarDialogoIngresoManual(context);
                      },
                    ),
                  ),
                ),
                
                // Contenido central del escáner
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.image, color: Colors.white54, size: 60),
                    const SizedBox(height: 16),
                    const Text(
                      'Escáner en espera...',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30.0),
                        ),
                      ),
                      onPressed: () {
                        // Lógica de escaneo futuro
                      },
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text(
                        'PRESIONE PARA ESCANEAR',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Zona inferior (Lista de productos)
          Expanded(
            child: Container(
              width: double.infinity,
              color: const Color(0xFFF3F4F6), 
              child: productosEscaneados.isEmpty
                  ? const Center(
                      child: Text(
                        'Ningún producto escaneado en este metro.',
                        style: TextStyle(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(16.0),
                      itemCount: productosEscaneados.length,
                      itemBuilder: (context, index) {
                        final item = productosEscaneados[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12.0),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ListTile(
                            leading: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.inventory_2, color: Colors.blue),
                            ),
                            title: Text(
                              item['nombre'], 
                              style: const TextStyle(fontWeight: FontWeight.bold)
                            ),
                            subtitle: Text('SKU: ${item['sku']} • Hora: ${item['hora']}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[800],
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    'Cant: ${item['cantidad']}', 
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                                  onPressed: () {
                                    setState(() {
                                      productosEscaneados.removeAt(index);
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      
      // Botón inferior fijo para Guardar Inventario
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, -5),
              )
            ],
          ),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF388E3C), 
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8.0),
              ),
              disabledBackgroundColor: Colors.grey[300],
              disabledForegroundColor: Colors.grey[500],
            ),
            onPressed: productosEscaneados.isEmpty 
                ? null 
                : () => _mostrarDialogoSincronizar(context),
            icon: const Icon(Icons.cloud_upload),
            label: const Text(
              'Guardar Toma de Inventario',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }
}