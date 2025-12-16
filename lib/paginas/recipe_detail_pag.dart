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

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.asset(imagePath, fit: BoxFit.cover),
            ),
            const SizedBox(height: 20),
            Text(category,
                style: const TextStyle(
                    fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500)),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.timer, size: 18, color: Colors.grey),
                const SizedBox(width: 6),
                Text(time, style: const TextStyle(fontSize: 14)),
              ],
            ),
            const SizedBox(height: 20),

            // 🔥 INFO DE TU RECETA (EDITABLE)
            const Text(
              "Ingredientes:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(_getIngredients(title)),

            const SizedBox(height: 20),
            const Text(
              "Preparación:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(_getPreparation(title)),
            const SizedBox(height: 80), // Espacio para el botón flotante
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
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
                            ? '✅ $title agregado a pedidos'
                            : '⚠️ Error al agregar a pedidos',
                      ),
                      backgroundColor: success ? Colors.teal : Colors.red,
                      duration: const Duration(seconds: 2),
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
        backgroundColor: isInOrders ? Colors.grey : Colors.teal,
        foregroundColor: Colors.white,
        icon: Icon(isInOrders ? Icons.check_circle : Icons.add_shopping_cart),
        label: Text(
          isInOrders ? 'Ya en pedidos' : 'Agregar a pedidos',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // 🔥 Método para obtener ingredientes según la receta
  static String _getIngredients(String recipeTitle) {
    switch (recipeTitle) {
      case "Mini muffins de avena":
        return "• 1½ tazas de avena integral en hojuelas\n"
            "• 1 taza de leche (puede ser vegetal)\n"
            "• 1 huevo grande\n"
            "• 2 cucharadas de miel o jarabe de maple\n"
            "• 1 cucharadita de polvo de hornear\n"
            "• ½ cucharadita de canela en polvo\n"
            "• 1 pizca de sal\n"
            "• ¼ taza de arándanos o chispas de chocolate (opcional)\n"
            "• Aceite en spray o mantequilla para engrasar";
      
      case "Tortilla de Espinaca":
        return "• 3 huevos grandes\n"
            "• 1 taza de espinacas frescas picadas\n"
            "• ¼ de cebolla finamente picada\n"
            "• 2 cucharadas de queso rallado (opcional)\n"
            "• 1 cucharada de aceite de oliva\n"
            "• Sal y pimienta al gusto\n"
            "• 1 pizca de ajo en polvo (opcional)\n"
            "• Tomate cherry para decorar (opcional)";
      
      case "Wrap Vegetal":
        return "• 2 tortillas integrales grandes\n"
            "• 1 taza de lechuga romana picada\n"
            "• ½ pepino en rodajas finas\n"
            "• ½ zanahoria rallada\n"
            "• ½ pimiento rojo en tiras\n"
            "• ¼ de aguacate en rebanadas\n"
            "• 2 cucharadas de hummus o queso crema\n"
            "• 1 cucharada de jugo de limón\n"
            "• Sal y pimienta al gusto\n"
            "• Aceite de oliva (opcional)";
      
      case "Smoothie de Fresa":
        return "• 1½ tazas de fresas frescas o congeladas\n"
            "• 1 plátano maduro\n"
            "• 1 taza de leche (puede ser vegetal: almendra, coco, avena)\n"
            "• ½ taza de yogur natural o griego\n"
            "• 1 cucharada de miel o edulcorante al gusto\n"
            "• 4-5 cubos de hielo (si usas fresas frescas)\n"
            "• Hojas de menta fresca para decorar (opcional)";
      
      default:
        return "• Ingrediente 1\n• Ingrediente 2\n• Ingrediente 3";
    }
  }

  // 🔥 Método para obtener preparación según la receta
  static String _getPreparation(String recipeTitle) {
    switch (recipeTitle) {
      case "Mini muffins de avena":
        return "1. Precalienta el horno a 180°C (350°F) y engrasa un molde para mini muffins con aceite en spray.\n\n"
            "2. En un bowl grande, mezcla la avena con la leche y deja reposar 5 minutos para que se hidrate.\n\n"
            "3. Agrega el huevo, la miel, el polvo de hornear, la canela y la sal. Mezcla bien hasta integrar.\n\n"
            "4. Incorpora los arándanos o chispas de chocolate si los usas, mezclando suavemente.\n\n"
            "5. Vierte la mezcla en los moldes para muffins, llenándolos hasta ¾ de su capacidad.\n\n"
            "6. Hornea por 12-15 minutos o hasta que estén dorados y al insertar un palillo salga limpio.\n\n"
            "7. Deja enfriar 5 minutos antes de desmoldar. ¡Disfruta tibios o guárdalos en un recipiente hermético!";
      
      case "Tortilla de Espinaca":
        return "1. Lava bien las espinacas y pícalas finamente. Si usas espinacas congeladas, descongélalas y escurre el exceso de agua.\n\n"
            "2. En una sartén pequeña, calienta el aceite de oliva a fuego medio y sofríe la cebolla 2-3 minutos hasta que esté transparente.\n\n"
            "3. Agrega las espinacas y cocina 1-2 minutos hasta que se reduzcan. Retira del fuego.\n\n"
            "4. En un bowl, bate los huevos con sal, pimienta y ajo en polvo. Incorpora las espinacas salteadas y el queso.\n\n"
            "5. Vierte la mezcla en la misma sartén a fuego medio-bajo y cocina 3-4 minutos sin revolver.\n\n"
            "6. Cuando los bordes estén firmes, voltea la tortilla con ayuda de un plato o cocina el otro lado tapando la sartén.\n\n"
            "7. Cocina 2-3 minutos más hasta que esté dorada. Sirve caliente, decorada con tomates cherry.";
      
      case "Wrap Vegetal":
        return "1. Lava y prepara todos los vegetales: pica la lechuga, corta el pepino en rodajas, ralla la zanahoria y corta el pimiento en tiras finas.\n\n"
            "2. Calienta ligeramente las tortillas en una sartén o microondas (15-20 segundos) para hacerlas más flexibles.\n\n"
            "3. Extiende el hummus o queso crema uniformemente sobre cada tortilla, dejando 2 cm libres en los bordes.\n\n"
            "4. Coloca la lechuga en el centro formando una línea horizontal, luego añade las capas de pepino, zanahoria, pimiento y aguacate.\n\n"
            "5. Rocía con jugo de limón, sal y pimienta al gusto. Agrega un hilo de aceite de oliva si deseas.\n\n"
            "6. Dobla los extremos laterales hacia adentro y enrolla firmemente desde abajo hacia arriba.\n\n"
            "7. Corta el wrap por la mitad en diagonal, asegura con palillos si es necesario. ¡Sirve inmediatamente!";
      
      case "Smoothie de Fresa":
        return "1. Lava bien las fresas frescas y retira las hojas. Si usas congeladas, no necesitas descongelarlas.\n\n"
            "2. Pela el plátano y córtalo en rodajas para facilitar el licuado.\n\n"
            "3. Coloca las fresas, el plátano, el yogur y la leche en la licuadora.\n\n"
            "4. Agrega la miel o edulcorante según tu preferencia de dulzor.\n\n"
            "5. Si usas fresas frescas, añade los cubos de hielo para obtener una textura más cremosa y fría.\n\n"
            "6. Licúa a alta velocidad durante 45-60 segundos hasta obtener una mezcla completamente suave y cremosa.\n\n"
            "7. Prueba y ajusta el dulzor si es necesario. Sirve inmediatamente en vasos fríos, decora con hojas de menta y disfruta.";
      
      default:
        return "1. Paso 1 de tu receta.\n2. Paso 2 de tu receta.\n3. Paso 3 de tu receta.";
    }
  }
}
