import 'dart:io';
import 'package:flutter/material.dart';
import 'screens/dashboard_screen.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {

  if (Platform.isWindows || Platform.isLinux) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  runApp(const LectorInventarioApp());
}

class LectorInventarioApp extends StatelessWidget {
  const LectorInventarioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lector de Inventario',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00796B)),
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  String? _sucursalSeleccionada;
  final List<String> _sucursales = ['Mulchen', 'Los Angeles', 'Concepcion'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 450),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(
                  Icons.eco, 
                  size: 80, 
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Sistema UnicoAdmin',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 28, 
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const Text(
                  'Control de Inventario',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16, 
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 40),
                
                // Campo Correo Electrónico
                TextFormField(
                  initialValue: 'superadmin@unico.cl', // Valor por defecto
                  decoration: InputDecoration(
                    labelText: 'Correo Electrónico',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                const SizedBox(height: 16),
                
                // Campo Contraseña
                TextFormField(
                  obscureText: true,
                  initialValue: '12345678', // Valor por defecto
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                ),
                const SizedBox(height: 16),

                // Dropdown Selección de Sucursal
                DropdownButtonFormField<String>(
                  decoration: InputDecoration(
                    labelText: 'Selecciona tu Sucursal / Bodega',
                    prefixIcon: const Icon(Icons.location_on, color: Color(0xFF00796B)),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  ),
                  hint: const Text('Seleccionar local...'),
                  value: _sucursalSeleccionada,
                  items: _sucursales.map((String sucursal) {
                    return DropdownMenuItem<String>(
                      value: sucursal,
                      child: Text(sucursal),
                    );
                  }).toList(),
                  onChanged: (String? nuevoValor) {
                    setState(() {
                      _sucursalSeleccionada = nuevoValor;
                    });
                  },
                ),
                const SizedBox(height: 32),

                // Botón Ingresar
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00796B), 
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                  ),
                  onPressed: () {
                    // Validación 
                    if (_sucursalSeleccionada != null) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DashboardScreen(
                            sucursal: _sucursalSeleccionada!,
                          ),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Por favor, selecciona una sucursal.')),
                      );
                    }
                  },
                  child: const Text(
                    'INGRESAR A LA APP',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

