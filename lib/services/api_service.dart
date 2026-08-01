import 'dart:convert';
import 'package:http/http.dart' as http;
import '../database/database_helper.dart'; 

class ApiService {
  static const String apiUrl = 'http://127.0.0.1:8000/api/sincronizar-inventario';

  // Le pasamos el 'metro' como parámetro para saber qué pasillo sincronizar
  static Future<bool> sincronizarInventarioLocal(String metro) async {
    try {
      // 1. Usamos la instancia de DatabaseHelper
      final dbHelper = DatabaseHelper.instance; 
      
      // 2. Usamos el metodo para buscar por metro
      final registrosLocales = await dbHelper.getEscaneosPorMetro(metro); 

      if (registrosLocales.isEmpty) {
        print("No hay datos en el metro $metro para sincronizar.");
        return false; 
      }

      // 3. Convierte los datos de SQLite al JSON de Laravel
      final Map<String, dynamic> payload = {
        "escaneos": registrosLocales.map((item) => {
          "sku": item['codigo_producto'].toString(), 
          "cantidad": item['cantidad'],             
          "metro": item['metro'].toString(),         
          "hora": "${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}:${DateTime.now().second.toString().padLeft(2, '0')}",
        }).toList()
      };

      // 4. Enviar a Laravel
      final response = await http.post(
        Uri.parse(apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(payload),
      );

      // 5. Procesar la respuesta
      if (response.statusCode == 200) {
        final jsonResponse = jsonDecode(response.body);
        print("✅ Éxito en Laravel: ${jsonResponse['message']}");
        
        // 6. Usa el metodo para vaciar solo los datos de ese metro
        await dbHelper.clearMetro(metro); 
        
        return true;
      } else {
        print("❌ Error del servidor Laravel: ${response.statusCode}");
        return false;
      }
    } catch (e) {
      print("❌ Error de conexión al intentar sincronizar: $e");
      return false;
    }
  }
}