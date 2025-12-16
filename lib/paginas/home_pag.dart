import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../config/orders_manager.dart';
import 'perfil_pag.dart'; 
import 'chat_pag.dart';
import 'recipe_detail_pag.dart';
import 'pedidos_pag.dart';



class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  String? userPlan; // Plan activo del usuario
  Color backgroundColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _checkSubscription(); // Verificar plan al iniciar
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 🔹 Verifica si hay un plan activo
  Future<void> _checkSubscription() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final doc = await _firestore.collection('subscriptions').doc(user.uid).get();
    if (doc.exists && (doc.data()?['active'] ?? false)) {
      setState(() {
        userPlan = doc.data()?['plan'];
        backgroundColor = const Color.fromARGB(255, 200, 238, 201); // Cambiar color si tiene plan
      });

      // Mostrar mensaje solo una vez después de construir la pantalla
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ahora estás suscrito al plan $userPlan ✅✅✅')),
        );
      });
    }
  }

  @override
Widget build(BuildContext context) {
  final List<Widget> screens = [
    RecipesScreen(backgroundColor: backgroundColor), // se usa el color actualizado
    const PedidosPage(),
    ChatPage(),
    PerfilPage(),
  ];

  return Scaffold(
    body: screens[_selectedIndex],
    bottomNavigationBar: BottomNavigationBar(
      currentIndex: _selectedIndex,
      selectedItemColor: Colors.teal,
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      onTap: (index) {
        setState(() => _selectedIndex = index);
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Inicio"),
        BottomNavigationBarItem(icon: Icon(Icons.list_alt_rounded), label: "Pedidos"),
        BottomNavigationBarItem(icon: Icon(Icons.chat_rounded), label: "Mensajes"),
        BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Perfil"),
      ],
    ),
  );
}

}

// Modificar RecipesScreen para aceptar color de fondo
class RecipesScreen extends StatelessWidget {
  final Color backgroundColor;
  const RecipesScreen({super.key, required this.backgroundColor});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inicio", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.teal,
        elevation: 1,
      ),
      backgroundColor: backgroundColor, // 🔹 Cambiar fondo según suscripción
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔍 Barra de búsqueda
            TextField(
              decoration: InputDecoration(
                hintText: "Buscar",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 16),

            // 🔘 Botones superiores
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: const [
                _ActionButton(icon: Icons.favorite, text: "Favoritos"),
                _ActionButton(icon: Icons.history, text: "Historial"),
                _ActionButton(icon: Icons.play_circle_fill, text: "Videos"),
              ],
            ),

            const SizedBox(height: 20),

            // 🖼️ Imagen principal
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(
                "assets/imagenes/principalima.png",
                height: 160,
                fit: BoxFit.cover,
              ),
            ),

            const SizedBox(height: 20),

            const _SectionHeader(title: "Te puede interesar"),
            const SizedBox(height: 12),
            const _InterestSection(),

            const SizedBox(height: 20),

            const _SectionHeader(title: "Recetas"),
            const SizedBox(height: 12),
            const _RecipesGrid(),
          ],
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ActionButton({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Ink(
          decoration: ShapeDecoration(
            color: Colors.grey.shade100,
            shape: const CircleBorder(),
          ),
          child: IconButton(
            icon: Icon(icon, color: Colors.teal),
            onPressed: () {},
          ),
        ),
        const SizedBox(height: 4),
        Text(text, style: const TextStyle(fontSize: 13, color: Colors.black)),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const Icon(Icons.chevron_right, color: Colors.grey),
      ],
    );
  }
}

class _InterestSection extends StatelessWidget {
  const _InterestSection();

  @override
  Widget build(BuildContext context) {
    final items = [
      ["Sándwiches\nrápidos", "assets/imagenes/sanwich.jpg"],
      ["Frutas\nCreativas", "assets/imagenes/frutascreativas.webp"],
      ["Batidos\nSaludables", "assets/imagenes/batidos.jpg"],
      ["Snacks\nDulces", "assets/imagenes/snakcs.webp"],
    ];

    return SizedBox(
      height: 100,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 14),
        itemBuilder: (context, i) {
          return Column(
            children: [
              ClipOval(
                child: Image.asset(
                  items[i][1],
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                items[i][0],
                style: const TextStyle(fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RecipesGrid extends StatelessWidget {
  const _RecipesGrid();

  @override
  Widget build(BuildContext context) {
    final recipes = [
      ["Mini muffins de avena", "Snack", "10 min", "assets/imagenes/muffin.webp"],
      ["Tortilla de Espinaca", "Sándwich", "7 min", "assets/imagenes/tortilla.jpg"],
      ["Wrap Vegetal", "Sándwich", "12 min", "assets/imagenes/wrap.webp"],
      ["Smoothie de Fresa", "Bebida", "8 min", "assets/imagenes/smothie.webp"],
    ];

    return GridView.builder(
      itemCount: recipes.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 330,
      ),
      itemBuilder: (context, i) {
        final r = recipes[i];
        return _RecipeCard(
          title: r[0],
          category: r[1],
          time: r[2],
          imagePath: r[3],
        );
      },
    );
  }
}

class _RecipeCard extends StatelessWidget {
  final String title;
  final String category;
  final String time;
  final String imagePath;

  const _RecipeCard({
    required this.title,
    required this.category,
    required this.time,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Imagen con gradiente overlay
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                child: Image.asset(
                  imagePath,
                  height: 110,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              // Gradiente sutil en la parte inferior de la imagen
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.3),
                      ],
                    ),
                  ),
                ),
              ),
              // Badge de categoría
              Positioned(
                top: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    category,
                    style: const TextStyle(
                      color: Colors.teal,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Título de la receta
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: Colors.black87,
                    height: 1.2,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                
                // Tiempo con icono
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: Colors.teal.shade700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      time,
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Botón mejorado
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => RecipeDetailPage(
                            title: title,
                            category: category,
                            time: time,
                            imagePath: imagePath,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "Ver receta",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
