import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'pantalla_emisor.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    // Inicializar Firebase con las opciones del proyecto
    final app = await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    print(
      "✅ Firebase conectado correctamente al proyecto: ${app.options.projectId}",
    );

    // Probar conexión con Firestore
    await probarFirestore();
  } catch (e) {
    print("❌ Error al conectar con Firebase: $e");
  }

  runApp(const EmisorApp());
}

// Función para probar la conexión con Firestore
Future<void> probarFirestore() async {
  try {
    final snapshot = await FirebaseFirestore.instance
        .collection('prueba')
        .get();
    print(
      "✅ Firestore conectado. Documentos en colección 'prueba': ${snapshot.docs.length}",
    );
  } catch (e) {
    print("❌ Error al conectar a Firestore: $e");
  }
}

class EmisorApp extends StatelessWidget {
  const EmisorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Emisor de Alertas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: const Color(0xFF007F5F),
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: const Color(0xFF007F5F),
          secondary: const Color(0xFF80B918),
        ),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const AlertaEmisorApp(),
    );
  }
}
