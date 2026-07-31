import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../config/orders_manager.dart';

class RecipeDetailPage extends StatelessWidget {
  final String title;
  final String category;
  final String time;
  final String imagePath;

  const RecipeDetailPage({
    super.key,
    required this.title,
    required this.category,
    required this.time,
    required this.imagePath,
  });

  @override
  Widget build(BuildContext context) {
    final ordersManager = context.watch<OrdersManager>();
    final isInOrders = ordersManager.isInOrders(title);
    final recipeData = _getRecipeData(title);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: _buildAppBar(context),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeroImage(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 20),
                        _buildCategoryAndTime(),
                        const SizedBox(height: 12),
                        _buildTitle(),
                        const SizedBox(height: 24),
                        _buildSection(
                          title: 'Ingredientes',
                          icon: Icons.restaurant_menu,
                          content: recipeData['ingredients'] ?? '',
                        ),
                        const SizedBox(height: 24),
                        _buildSection(
                          title: 'Preparación',
                          icon: Icons.kitchen,
                          content: recipeData['preparation'] ?? '',
                        ),
                        const SizedBox(height: 32),
                        _buildAdditionalInfo(),
                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFloatingButton(context, ordersManager, isInOrders),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      foregroundColor: Colors.teal.shade700,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded),
        onPressed: () => Navigator.pop(context),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 18,
          color: Colors.black87,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      actions: [
        IconButton(
          icon: Icon(
            Icons.favorite_border_rounded,
            color: Colors.teal.shade700,
          ),
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text(' Agregado a favoritos'),
                backgroundColor: Colors.teal,
                behavior: SnackBarBehavior.floating,
                duration: Duration(seconds: 1),
              ),
            );
          },
        ),
        IconButton(
          icon: Icon(
            Icons.share_rounded,
            color: Colors.teal.shade700,
          ),
          onPressed: () {
            // Implementar compartir
          },
        ),
      ],
    );
  }

  Widget _buildHeroImage() {
    return Stack(
      children: [
        Container(
          height: 280,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(30),
            ),
            image: DecorationImage(
              image: AssetImage(imagePath),
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          child: Container(
            height: 80,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(30),
              ),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.transparent,
                  Colors.grey.shade900.withOpacity(0.6),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          top: 20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.access_time_rounded,
                  size: 16,
                  color: Colors.teal.shade700,
                ),
                const SizedBox(width: 6),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.teal.shade700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryAndTime() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_offer_outlined,
            size: 16,
            color: Colors.teal.shade700,
          ),
          const SizedBox(width: 6),
          Text(
            category,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.teal.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
        letterSpacing: -0.5,
        height: 1.2,
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required String content,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.teal.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: Colors.teal.shade700,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              content,
              style: TextStyle(
                fontSize: 15,
                height: 1.8,
                color: Colors.grey.shade800,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAdditionalInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.teal.shade50.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.teal.shade100),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildInfoItem(
            icon: Icons.restaurant_menu,
            label: 'Receta',
            value: category,
          ),
          _buildDivider(),
          _buildInfoItem(
            icon: Icons.timer,
            label: 'Tiempo',
            value: time,
          ),
          _buildDivider(),
          _buildInfoItem(
            icon: Icons.star,
            label: 'Calificación',
            value: '4.5 ★',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.teal.shade700,
          size: 22,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.teal.shade700,
          ),
        ),
      ],
    );
  }

  Widget _buildDivider() {
    return Container(
      height: 35,
      width: 1,
      color: Colors.teal.shade200.withOpacity(0.5),
    );
  }

  Widget _buildFloatingButton(
    BuildContext context,
    OrdersManager ordersManager,
    bool isInOrders,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '⏱️',
                    style: TextStyle(fontSize: 20),
                  ),
                  Text(
                    time,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.teal.shade700,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: SizedBox(
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: isInOrders
                      ? null
                      : () async {
                          final success = await ordersManager.addOrder(
                            title: title,
                            category: category,
                            time: time,
                            imagePath: imagePath,
                          );

                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  success
                                      ? ' $title agregado a pedidos'
                                      : ' Error al agregar a pedidos',
                                ),
                                backgroundColor: success ? Colors.teal : Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isInOrders ? Colors.grey.shade400 : Colors.teal.shade700,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: Colors.grey.shade300,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  icon: Icon(
                    isInOrders ? Icons.check_circle : Icons.add_shopping_cart_rounded,
                    size: 24,
                  ),
                  label: Text(
                    isInOrders ? 'En tu lista' : 'Agregar a pedidos',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, String> _getRecipeData(String recipeTitle) {
    switch (recipeTitle) {
      case "Mini muffins de avena":
        return {
          'ingredients': "• 1½ tazas de avena integral en hojuelas\n"
              "• 1 taza de leche (puede ser vegetal)\n"
              "• 1 huevo grande\n"
              "• 2 cucharadas de miel o jarabe de maple\n"
              "• 1 cucharadita de polvo de hornear\n"
              "• ½ cucharadita de canela en polvo\n"
              "• 1 pizca de sal\n"
              "• ¼ taza de arándanos o chispas de chocolate (opcional)",
          'preparation': "1. Precalienta el horno a 180°C (350°F) y engrasa un molde para mini muffins con aceite en spray.\n\n"
              "2. En un bowl grande, mezcla la avena con la leche y deja reposar 5 minutos para que se hidrate.\n\n"
              "3. Agrega el huevo, la miel, el polvo de hornear, la canela y la sal. Mezcla bien hasta integrar.\n\n"
              "4. Incorpora los arándanos o chispas de chocolate si los usas, mezclando suavemente.\n\n"
              "5. Vierte la mezcla en los moldes para muffins, llenándolos hasta ¾ de su capacidad.\n\n"
              "6. Hornea por 12-15 minutos o hasta que estén dorados y al insertar un palillo salga limpio.\n\n"
              "7. Deja enfriar 5 minutos antes de desmoldar. ¡Disfruta tibios o guárdalos en un recipiente hermético!",
        };
      
      case "Tortilla de Espinaca":
        return {
          'ingredients': "• 3 huevos grandes\n"
              "• 1 taza de espinacas frescas picadas\n"
              "• ¼ de cebolla finamente picada\n"
              "• 2 cucharadas de queso rallado (opcional)\n"
              "• 1 cucharada de aceite de oliva\n"
              "• Sal y pimienta al gusto\n"
              "• 1 pizca de ajo en polvo (opcional)",
          'preparation': "1. Lava bien las espinacas y pícalas finamente. Si usas espinacas congeladas, descongélalas y escurre el exceso de agua.\n\n"
              "2. En una sartén pequeña, calienta el aceite de oliva a fuego medio y sofríe la cebolla 2-3 minutos hasta que esté transparente.\n\n"
              "3. Agrega las espinacas y cocina 1-2 minutos hasta que se reduzcan. Retira del fuego.\n\n"
              "4. En un bowl, bate los huevos con sal, pimienta y ajo en polvo. Incorpora las espinacas salteadas y el queso.\n\n"
              "5. Vierte la mezcla en la misma sartén a fuego medio-bajo y cocina 3-4 minutos sin revolver.\n\n"
              "6. Cuando los bordes estén firmes, voltea la tortilla con ayuda de un plato o cocina el otro lado tapando la sartén.\n\n"
              "7. Cocina 2-3 minutos más hasta que esté dorada. Sirve caliente, decorada con tomates cherry.",
        };
      
      case "Wrap Vegetal":
        return {
          'ingredients': "• 2 tortillas integrales grandes\n"
              "• 1 taza de lechuga romana picada\n"
              "• ½ pepino en rodajas finas\n"
              "• ½ zanahoria rallada\n"
              "• ½ pimiento rojo en tiras\n"
              "• ¼ de aguacate en rebanadas\n"
              "• 2 cucharadas de hummus o queso crema\n"
              "• 1 cucharada de jugo de limón\n"
              "• Sal y pimienta al gusto",
          'preparation': "1. Lava y prepara todos los vegetales: pica la lechuga, corta el pepino en rodajas, ralla la zanahoria y corta el pimiento en tiras finas.\n\n"
              "2. Calienta ligeramente las tortillas en una sartén o microondas (15-20 segundos) para hacerlas más flexibles.\n\n"
              "3. Extiende el hummus o queso crema uniformemente sobre cada tortilla, dejando 2 cm libres en los bordes.\n\n"
              "4. Coloca la lechuga en el centro formando una línea horizontal, luego añade las capas de pepino, zanahoria, pimiento y aguacate.\n\n"
              "5. Rocía con jugo de limón, sal y pimienta al gusto. Agrega un hilo de aceite de oliva si deseas.\n\n"
              "6. Dobla los extremos laterales hacia adentro y enrolla firmemente desde abajo hacia arriba.\n\n"
              "7. Corta el wrap por la mitad en diagonal, asegura con palillos si es necesario. ¡Sirve inmediatamente!",
        };
      
      case "Smoothie de Fresa":
        return {
          'ingredients': "• 1½ tazas de fresas frescas o congeladas\n"
              "• 1 plátano maduro\n"
              "• 1 taza de leche (puede ser vegetal: almendra, coco, avena)\n"
              "• ½ taza de yogur natural o griego\n"
              "• 1 cucharada de miel o edulcorante al gusto\n"
              "• 4-5 cubos de hielo (si usas fresas frescas)\n"
              "• Hojas de menta fresca para decorar (opcional)",
          'preparation': "1. Lava bien las fresas frescas y retira las hojas. Si usas congeladas, no necesitas descongelarlas.\n\n"
              "2. Pela el plátano y córtalo en rodajas para facilitar el licuado.\n\n"
              "3. Coloca las fresas, el plátano, el yogur y la leche en la licuadora.\n\n"
              "4. Agrega la miel o edulcorante según tu preferencia de dulzor.\n\n"
              "5. Si usas fresas frescas, añade los cubos de hielo para obtener una textura más cremosa y fría.\n\n"
              "6. Licúa a alta velocidad durante 45-60 segundos hasta obtener una mezcla completamente suave y cremosa.\n\n"
              "7. Prueba y ajusta el dulzor si es necesario. Sirve inmediatamente en vasos fríos, decora con hojas de menta y disfruta.",
        };
      
      default:
        return {
          'ingredients': "• Ingrediente 1\n• Ingrediente 2\n• Ingrediente 3",
          'preparation': "1. Paso 1 de tu receta.\n2. Paso 2 de tu receta.\n3. Paso 3 de tu receta.",
        };
    }
  }
}