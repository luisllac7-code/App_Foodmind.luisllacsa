import 'package:flutter/material.dart';
import 'payment_pag.dart'; // Asegúrate de importar tu PaymentPage

class MembresiaPage extends StatelessWidget {
  const MembresiaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5FAF6), // verde muy suave tipo Android
      appBar: AppBar(
        backgroundColor: Colors.green[700],
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'FoodMind Premium',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            children: [
              const SizedBox(height: 20),

              // 🧠 Logo
              Image.asset(
                'assets/imagenes/logo.png',
                height: 110,
              ),
              const SizedBox(height: 24),

              // 💚 Título
              const Text(
                '¡Desbloquea todo tu\nPotencial Nutricional!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: Colors.green,
                ),
              ),
              const SizedBox(height: 20),

              // 📝 Lista de beneficios
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _Benefit(text: 'Planes de comidas personalizados.'),
                  _Benefit(text: 'Acceso ilimitado a recetas.'),
                  _Benefit(text: 'Seguimiento de macro y calorías.'),
                  _Benefit(text: 'Listas de compras inteligentes.'),
                  _Benefit(text: 'Experiencia SIN PUBLICIDAD.'),
                ],
              ),

              const SizedBox(height: 30),

              // 💳 Tarjetas de planes
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Expanded(
                    child: _PlanCard(
                      titulo: "Mensual",
                      precio: "S/9.90",
                      detalle: "al Mes",
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _PlanCard(
                      titulo: "Anual",
                      precio: "S/99.90",
                      detalle: "al Año",
                      destacado: true,
                    ),
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: _PlanCard(
                      titulo: "Semestral",
                      precio: "S/50.90",
                      detalle: "al Semestre",
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 40),

              // 🧾 Footer
              const Text(
                'Cancelar en cualquier momento.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Política de Privacidad  ·  Términos y Condiciones',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ✅ Widget beneficio tipo lista Android
class _Benefit extends StatelessWidget {
  final String text;
  const _Benefit({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(color: Colors.green, fontSize: 18),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }
}

// 💳 Tarjeta de plan tipo Android (Material Design)
class _PlanCard extends StatelessWidget {
  final String titulo;
  final String precio;
  final String detalle;
  final bool destacado;

  const _PlanCard({
    required this.titulo,
    required this.precio,
    required this.detalle,
    this.destacado = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      elevation: destacado ? 6 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: destacado
            ? const BorderSide(color: Colors.green, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Text(
              titulo,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: destacado ? Colors.green : Colors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              precio,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              detalle,
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              ),
              onPressed: () {
                // Convertimos el precio a double
                double price =
                    double.tryParse(precio.replaceAll(RegExp(r'[^\d.]'), '')) ??
                        0.0;

                // Navegamos a PaymentPage
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => PaymentPage(
                      plan: titulo,
                      price: price,
                    ),
                  ),
                );
              },
              child: const Text("Seleccionar"),
            ),
          ],
        ),
      ),
    );
  }
}
