import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AlertaEmisorApp extends StatefulWidget {
  const AlertaEmisorApp({super.key});

  @override
  State<AlertaEmisorApp> createState() => _AlertaEmisorAppState();
}

class _AlertaEmisorAppState extends State<AlertaEmisorApp> {
  String? tipoEmergencia;
  final TextEditingController nombreController = TextEditingController();
  final TextEditingController ubicacionController = TextEditingController();
  bool enviando = false;

  Future<void> enviarAlerta() async {
    if (tipoEmergencia == null || ubicacionController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor completa los campos obligatorios'),
        ),
      );
      return;
    }

    setState(() => enviando = true);

    try {
      final db = FirebaseFirestore.instance;

      await db.collection('alertas').add({
        'tipo': tipoEmergencia,
        'personas': nombreController.text.isEmpty
            ? 'No especificado'
            : nombreController.text,
        'ubicacion': ubicacionController.text,
        'fecha': FieldValue.serverTimestamp(),
      });

      // Si todo va bien, redirigir a pantalla de éxito
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => AlertaEnviada(tipo: tipoEmergencia!)),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error al enviar la alerta: $e')));
    } finally {
      setState(() => enviando = false);
    }
  }

  Widget buildTipoEmergencia(String tipo, IconData icono, Color color) {
    final esSeleccionado = tipoEmergencia == tipo;
    return GestureDetector(
      onTap: () => setState(() => tipoEmergencia = tipo),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: esSeleccionado ? color : Colors.grey.shade300,
            width: 2,
          ),
          color: esSeleccionado ? color.withOpacity(0.1) : Colors.white,
        ),
        child: ListTile(
          leading: Icon(icono, color: color),
          title: Text(
            tipo,
            style: TextStyle(color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alerta GOBANT'),
        backgroundColor: const Color(0xFF007F5F),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFF007F5F),
              size: 60,
            ),
            const SizedBox(height: 10),
            const Text(
              'Alerta GOBANT',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF007F5F),
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Sistema de alerta de emergencia de la Gobernación de Antioquia',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 25),

            // Tipos de emergencia
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Tipo de Emergencia *',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 10),
            buildTipoEmergencia(
              'Incendio',
              Icons.local_fire_department,
              Colors.red,
            ),
            buildTipoEmergencia(
              'Emergencia médica',
              Icons.favorite,
              Colors.pink,
            ),
            buildTipoEmergencia(
              'Alteración del orden interno',
              Icons.warning,
              Colors.amber.shade800,
            ),

            const SizedBox(height: 20),
            TextField(
              controller: nombreController,
              decoration: const InputDecoration(
                labelText: 'Personas implicadas',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: ubicacionController,
              decoration: const InputDecoration(
                labelText: 'Ubicación *',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: enviando ? null : enviarAlerta,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007F5F),
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: enviando
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Enviar Alerta',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AlertaEnviada extends StatelessWidget {
  final String tipo;
  const AlertaEnviada({super.key, required this.tipo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 80),
              const SizedBox(height: 20),
              const Text(
                'Alerta Enviada',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'La alerta por $tipo ha sido enviada.\nMantén la calma, aléjate del área afectada y sigue las rutas de evacuación. '
                'Si puedes hacerlo sin ponerte en riesgo, ayuda a quienes necesiten apoyo.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 15),
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF007F5F),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                ),
                child: const Text(
                  'Nueva Alerta',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
