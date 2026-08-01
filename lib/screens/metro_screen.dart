import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../services/api_service.dart';

// Pantalla de escaneo
class MetroScreen extends StatefulWidget {
  final String numeroMetro;

  const MetroScreen({Key? key, required this.numeroMetro}) : super(key: key);

  @override
  State<MetroScreen> createState() => _MetroScreenState();

  
}

class _MetroScreenState extends State<MetroScreen> {
  // Lista temporal para almacenar los productos escaneados
  List<Map<String, dynamic>> productosEscaneados = [];

  @override
  void initState() {
    super.initState();
    _cargarEscaneos(); // Carga el inventario guardado apenas se construye la pantalla
  }

 // :::::: Funcion para cargar los datos ::::::::::::::::::::::::::::::::::::::::::
  Future<void> _cargarEscaneos() async {
    final datosSQLite = await DatabaseHelper.instance.getEscaneosPorMetro(widget.numeroMetro);
    
    setState(() {
      productosEscaneados.clear();
      
      for (var fila in datosSQLite) {
        //  Lógica para formatear la hora
        String horaFormateada = '--:--:--';
        // Ojo: Cambia 'fecha' por el nombre real de tu columna en SQLite si se llama distinto (ej. 'created_at')
        if (fila['fecha'] != null) {
          try {
            DateTime fechaParsed = DateTime.parse(fila['fecha'].toString());
            horaFormateada = '${fechaParsed.hour.toString().padLeft(2, '0')}:${fechaParsed.minute.toString().padLeft(2, '0')}:${fechaParsed.second.toString().padLeft(2, '0')}';
          } catch (e) {
            print('Error parseando fecha: $e');
          }
        }

        productosEscaneados.add({
          'id': fila['id'],
          'sku': fila['codigo_producto'],
          'nombre': 'PRUEBA', 
          'cantidad': fila['cantidad'].toString(),
          'hora': horaFormateada 
        });
      }
    });
  }

// :::::::: Funcion para eliminar registros ::::::::::::::::::::::::::::::::::
  Future<void> _eliminarRegistro(int id) async {
    // 1. Borra el registro físico en SQLite
    await DatabaseHelper.instance.deleteEscaneo(id);
    
    // 2. Refresca la pantalla leyendo los datos que quedaron
    await _cargarEscaneos();
  }

  // :::::::: Funciones de los Modales ::::::::::::::::::::::::::::::::::::::::::::::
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
                // 1. Async para interactuar con la bd
                onPressed: () async { 
                  if (cantidadController.text.isNotEmpty) {
                    
                    // 2. Armar mapa para sqlite
                    Map<String, dynamic> nuevoRegistro = {
                      'local': 'Sato', 
                      'inventario_id': 1, 
                      // CORRECCIÓN: Cambiamos '1000' por widget.numeroMetro
                      'metro': widget.numeroMetro, 
                      'codigo_producto': sku, 
                      'cantidad': double.tryParse(cantidadController.text.replaceAll(',', '.')) ?? 0.0,
                      // CORRECCIÓN: Forzamos el guardado de la fecha exacta de este momento
                      'fecha': DateTime.now().toIso8601String(), 
                    };

                    // 3. Guardado en bd local
                    await DatabaseHelper.instance.insertEscaneo(nuevoRegistro);

                    // 4. Actualiza UI leyendo desde SQLite
                    await _cargarEscaneos();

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


  Future<void> _mostrarDialogoSincronizar(BuildContext context) async {
    showDialog(
      context: context,
      barrierDismissible: false, // Evita que se cierre tocando afuera mientras procesa
      builder: (BuildContext dialogContext) {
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
            'Se consolidarán los ${productosEscaneados.length} productos registrados en el Metro N° ${widget.numeroMetro}.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext); // Cierra el modal sin hacer nada
              },
              child: const Text(
                'Revisar Más',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF388E3C),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onPressed: () async {
                // 1. Cierra el modal inmediatamente para que el usuario no haga doble clic
                Navigator.pop(dialogContext);

                // 2. Muestra un aviso de que está cargando
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sincronizando con el servidor...'),
                    duration: Duration(seconds: 2),
                  ),
                );

                // 3. Ejecuta la petición POST hacia Laravel
                bool exito = await ApiService.sincronizarInventarioLocal(widget.numeroMetro);

                // 4. Maneja la respuesta
                if (exito) {
                  // Mostrar éxito
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Sincronización exitosa. Registros guardados.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  
                  // 5. Limpia la lista en la interfaz visual
                  setState(() {
                    productosEscaneados.clear();
                  });
                } else {
                  // Muestra error
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Error de conexión. Los datos siguen guardados localmente.'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              },
              child: const Text(
                'Confirmar y Enviar',
                style: TextStyle(color: Colors.white),
              ),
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
          // ::::::::::::::::::: ZONA DE ESCANER ::::::::::::::::::::::::::::::::::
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
          
          // :::::::::::::::::::: LISTA DE PRODUCTOS ::::::::::::::::::::::::::::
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
                                    // 1. Levantamos el diálogo de confirmación
                                    showDialog(
                                      context: context,
                                      builder: (BuildContext context) {
                                        return AlertDialog(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(16.0),
                                          ),
                                          title: const Row(
                                            children: [
                                              Icon(Icons.warning_amber_rounded, color: Colors.orange),
                                              SizedBox(width: 8),
                                              Text('Eliminar Registro'),
                                            ],
                                          ),
                                          content: Text('¿Estás seguro de que deseas eliminar el producto con SKU: ${item['sku']}?'),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.pop(context), // Cierra el modal sin hacer nada
                                              child: const Text('Cancelar', style: TextStyle(color: Colors.grey)),
                                            ),
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor: Colors.red,
                                                foregroundColor: Colors.white,
                                                shape: RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(8.0),
                                                ),
                                              ),
                                              onPressed: () {
                                                Navigator.pop(context); // Cierra el modal primero
                                                
                                                // 2. Elimina en SQLite usando el ID
                                                if (item['id'] != null) {
                                                  _eliminarRegistro(item['id']);
                                                }
                                              },
                                              child: const Text('Eliminar'),
                                            ),
                                          ],
                                        );
                                      },
                                    );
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