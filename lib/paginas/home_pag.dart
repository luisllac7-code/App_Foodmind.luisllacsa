import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../config/orders_manager.dart';
import 'perfil_pag.dart';
import 'chat_pag.dart';
import 'recipe_detail_pag.dart';
import 'pedidos_pag.dart';
import 'app_localizations.dart'; 

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;
  Color backgroundColor = Colors.white;

  @override
  void initState() {
    super.initState();
    _checkSubscription();
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _checkSubscription() async {
    final user = _auth.currentUser;
    if (user == null) return;
    final doc = await _firestore.collection('subscriptions').doc(user.uid).get();
    if (doc.exists && (doc.data()?['active'] ?? false)) {
      setState(() => backgroundColor = const Color.fromARGB(255, 240, 248, 241));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: [
      RecipesScreen(backgroundColor: backgroundColor),
      const PedidosPage(),
      const ChatPage(),
      const PerfilPage(),
    ][_selectedIndex],
    bottomNavigationBar: BottomNavigationBar(
      currentIndex: _selectedIndex,
      selectedItemColor: Colors.teal.shade700,
      unselectedItemColor: Colors.grey.shade500,
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      elevation: 0,
      onTap: (index) => setState(() => _selectedIndex = index),
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: "Inicio"),
        BottomNavigationBarItem(icon: Icon(Icons.list_alt_rounded), label: "Pedidos"),
        BottomNavigationBarItem(icon: Icon(Icons.chat_rounded), label: "Mensajes"),
        BottomNavigationBarItem(icon: Icon(Icons.person_rounded), label: "Perfil"),
      ],
    ),
  );
}

class RecipesScreen extends StatefulWidget {
  final Color backgroundColor;
  const RecipesScreen({super.key, required this.backgroundColor});

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  String _searchQuery = '';
  Set<String> _favorites = {};
  
  final List<Map<String, dynamic>> allRecipes = const [
    {'title': 'Mini Muffins de Avena', 'category': 'Snack', 'subcategory': 'Dulces', 'time': '10 min', 'imagePath': 'assets/imagenes/muffin.webp', 'rating': 4.5},
    {'title': 'Tortilla de Espinaca', 'category': 'Sándwich', 'subcategory': 'Rápidos', 'time': '7 min', 'imagePath': 'assets/imagenes/tortilla.jpg', 'rating': 4.7},
    {'title': 'Wrap Vegetal', 'category': 'Sándwich', 'subcategory': 'Rápidos', 'time': '12 min', 'imagePath': 'assets/imagenes/wrap.webp', 'rating': 4.3},
    {'title': 'Smoothie de Fresa', 'category': 'Bebida', 'subcategory': 'Saludables', 'time': '8 min', 'imagePath': 'assets/imagenes/smothie.webp', 'rating': 4.8},
    {'title': 'Sándwich de Aguacate', 'category': 'Sándwich', 'subcategory': 'Rápidos', 'time': '5 min', 'imagePath': 'assets/imagenes/sanwich.jpg', 'rating': 4.6},
    {'title': 'Batido de Frutas', 'category': 'Bebida', 'subcategory': 'Saludables', 'time': '6 min', 'imagePath': 'assets/imagenes/batidos.jpg', 'rating': 4.4},
    {'title': 'Snack de Frutas', 'category': 'Snack', 'subcategory': 'Creativas', 'time': '3 min', 'imagePath': 'assets/imagenes/frutascreativas.webp', 'rating': 4.2},
    {'title': 'Galletas Saludables', 'category': 'Snack', 'subcategory': 'Dulces', 'time': '15 min', 'imagePath': 'assets/imagenes/snakcs.webp', 'rating': 4.0},
  ];

  void _toggleFavorite(String title) => setState(() => _favorites.contains(title) ? _favorites.remove(title) : _favorites.add(title));

  void _navigateToFiltered(String filter) => Navigator.push(context, MaterialPageRoute(builder: (_) => FilteredRecipesPage(filter: filter, recipes: allRecipes)));

  void _showAllRecipes() => Navigator.push(context, MaterialPageRoute(builder: (_) => AllRecipesPage(recipes: allRecipes)));

  void _showFavorites() {
    final favRecipes = allRecipes.where((r) => _favorites.contains(r['title'])).toList();
    Navigator.push(context, MaterialPageRoute(builder: (_) => FavoritesPage(recipes: favRecipes, onToggleFavorite: _toggleFavorite)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: widget.backgroundColor,
    appBar: AppBar(
      title: Text(AppLocalizations.of(context).translate('explore_recipes'), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
      backgroundColor: Colors.white,
      foregroundColor: Colors.teal.shade700,
      elevation: 0,
      actions: [
        IconButton(
          icon: Badge(label: Text(_favorites.length.toString()), child: const Icon(Icons.favorite_border)),
          onPressed: _showFavorites,
        ),
        IconButton(icon: const Icon(Icons.notifications_outlined), onPressed: () {}),
      ],
    ),
    body: SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSearchBar(),
          const SizedBox(height: 28),
          _buildBanner(),
          const SizedBox(height: 28),
          const _SectionHeader(titleKey: "you_may_like"),
          const SizedBox(height: 16),
          _InterestSection(onTap: _navigateToFiltered),
          const SizedBox(height: 32),
          const _SectionHeader(titleKey: "popular_recipes", showSeeAll: true),
          const SizedBox(height: 16),
          _RecipesGrid(recipes: allRecipes.take(4).toList(), favorites: _favorites, onToggleFavorite: _toggleFavorite),
          const SizedBox(height: 20),
        ],
      ),
    ),
  );

  Widget _buildSearchBar() => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 10, offset: const Offset(0, 4))],
    ),
    child: TextField(
      onChanged: (v) => setState(() => _searchQuery = v),
      decoration: InputDecoration(
        hintText: AppLocalizations.of(context).translate('search_hint'),
        hintStyle: TextStyle(color: Colors.grey.shade400),
        prefixIcon: Icon(Icons.search, color: Colors.teal.shade700),
        suffixIcon: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(12)),
          child: const Icon(Icons.tune, color: Colors.teal),
        ),
        border: InputBorder.none,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
      ),
    ),
  );

  Widget _buildBanner() => ClipRRect(
    borderRadius: BorderRadius.circular(20),
    child: Stack(
      children: [
        Image.asset("assets/imagenes/principalima.png", height: 180, width: double.infinity, fit: BoxFit.cover),
        Container(
          height: 180,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Colors.black.withOpacity(0.4), Colors.transparent],
            ),
          ),
        ),
        Positioned(
          left: 24,
          bottom: 24,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(color: Colors.teal.shade700, borderRadius: BorderRadius.circular(20)),
                child: Text(
                  AppLocalizations.of(context).translate('featured'),
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppLocalizations.of(context).translate('recipe_of_the_day'),
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  final String titleKey;
  final bool showSeeAll;
  const _SectionHeader({required this.titleKey, this.showSeeAll = false});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        AppLocalizations.of(context).translate(titleKey),
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
      if (showSeeAll)
        TextButton(
          onPressed: () => context.findAncestorStateOfType<_RecipesScreenState>()?._showAllRecipes(),
          child: Text(
            AppLocalizations.of(context).translate('see_all'),
            style: TextStyle(color: Colors.teal.shade700, fontWeight: FontWeight.w600),
          ),
        ),
    ],
  );
}

class _InterestSection extends StatelessWidget {
  final Function(String) onTap;
  const _InterestSection({required this.onTap});

  @override
  Widget build(BuildContext context) {
    const items = [
      ["Sándwiches\nRápidos", "assets/imagenes/sanwich.jpg", "Rápidos"],
      ["Frutas\nCreativas", "assets/imagenes/frutascreativas.webp", "Creativas"],
      ["Batidos\nSaludables", "assets/imagenes/batidos.jpg", "Saludables"],
      ["Snacks\nDulces", "assets/imagenes/snakcs.webp", "Dulces"],
    ];

    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 16),
        itemBuilder: (context, i) => GestureDetector(
          onTap: () => onTap(items[i][2]),
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.teal.shade300, width: 3),
                  boxShadow: [
                    BoxShadow(color: Colors.teal.shade100.withOpacity(0.5), blurRadius: 12, offset: const Offset(0, 4)),
                    BoxShadow(color: Colors.teal.shade200.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 8)),
                  ],
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Colors.white, Color.fromARGB(255, 240, 248, 241)],
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: ClipOval(child: Image.asset(items[i][1], width: 64, height: 64, fit: BoxFit.cover)),
                ),
              ),
              const SizedBox(height: 8),
              Text(items[i][0], style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500), textAlign: TextAlign.center),
              Icon(Icons.arrow_forward_ios, size: 10, color: Colors.teal.shade300),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecipesGrid extends StatelessWidget {
  final List<Map<String, dynamic>> recipes;
  final Set<String> favorites;
  final Function(String) onToggleFavorite;
  const _RecipesGrid({required this.recipes, required this.favorites, required this.onToggleFavorite});

  @override
  Widget build(BuildContext context) => GridView.builder(
    itemCount: recipes.length,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      mainAxisExtent: 300,
    ),
    itemBuilder: (context, i) {
      final r = recipes[i];
      return _RecipeCard(
        title: r['title'],
        category: r['category'],
        time: r['time'],
        imagePath: r['imagePath'],
        rating: r['rating'],
        isFavorite: favorites.contains(r['title']),
        onToggleFavorite: onToggleFavorite,
      );
    },
  );
}

class _RecipeCard extends StatelessWidget {
  final String title, category, time, imagePath;
  final double rating;
  final bool isFavorite;
  final Function(String) onToggleFavorite;

  const _RecipeCard({
    required this.title, 
    required this.category, 
    required this.time, 
    required this.imagePath, 
    required this.rating,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 12, offset: const Offset(0, 4))],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Image.asset(imagePath, height: 120, width: double.infinity, fit: BoxFit.cover),
            ),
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
                    colors: [Colors.transparent, Colors.black.withOpacity(0.4)],
                  ),
                ),
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 2))],
                ),
                child: Text(category, style: TextStyle(color: Colors.teal.shade700, fontSize: 11, fontWeight: FontWeight.bold)),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              child: GestureDetector(
                onTap: () => onToggleFavorite(title),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.95),
                    shape: BoxShape.circle,
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 6, offset: const Offset(0, 2))],
                  ),
                  child: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? Colors.red : Colors.grey.shade400,
                    size: 18,
                  ),
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.black87), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.access_time_rounded, size: 14, color: Colors.teal.shade700),
                  const SizedBox(width: 4),
                  Expanded(child: Text(time, style: TextStyle(fontSize: 12, color: Colors.grey.shade600))),
                  const SizedBox(width: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                    decoration: BoxDecoration(color: Colors.teal.shade50, borderRadius: BorderRadius.circular(8)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, size: 10, color: Colors.amber.shade600),
                        const SizedBox(width: 2),
                        Text(rating.toStringAsFixed(1), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: Colors.grey.shade700)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => RecipeDetailPage(
                    title: title, category: category, time: time, imagePath: imagePath
                  ))),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal.shade700,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  // 🔥 CORREGIDO: Sin const, traduciendo el texto y cerrando bien
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        AppLocalizations.of(context).translate('view_recipe'),
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 6),
                      const Icon(Icons.arrow_forward_rounded, size: 18),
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

class FavoritesPage extends StatelessWidget {
  final List<Map<String, dynamic>> recipes;
  final Function(String) onToggleFavorite;
  const FavoritesPage({super.key, required this.recipes, required this.onToggleFavorite});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(AppLocalizations.of(context).translate('my_favorites')),
      backgroundColor: Colors.white,
      foregroundColor: Colors.teal.shade700,
      elevation: 0,
      actions: [
        if (recipes.isNotEmpty)
          TextButton(
            onPressed: () => showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: Text(AppLocalizations.of(context).translate('delete_all')),
                content: Text(AppLocalizations.of(context).translate('delete_all_confirm')),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(AppLocalizations.of(context).translate('cancel')),
                  ),
                  TextButton(
                    onPressed: () {
                      for (var recipe in recipes) onToggleFavorite(recipe['title']);
                      Navigator.of(context).pop(); 
                      Navigator.of(context).pop(); 
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(AppLocalizations.of(context).translate('favorites_deleted')),
                          backgroundColor: Colors.teal,
                        ),
                      );
                    },
                    child: Text(
                      AppLocalizations.of(context).translate('delete_all'),
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            ),
            child: Text(
              AppLocalizations.of(context).translate('delete_all'),
              style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.w600),
            ),
          ),
      ],
    ),
    body: recipes.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_border, size: 80, color: Colors.grey.shade300),
                const SizedBox(height: 16),
                Text(
                  AppLocalizations.of(context).translate('no_favorites'),
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                ),
                const SizedBox(height: 8),
                Text(
                  AppLocalizations.of(context).translate('add_favorites_hint'),
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                ),
              ],
            ),
          )
        : GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              mainAxisExtent: 300,
            ),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final r = recipes[index];
              return _RecipeCard(
                title: r['title'],
                category: r['category'],
                time: r['time'],
                imagePath: r['imagePath'],
                rating: r['rating'],
                isFavorite: true,
                onToggleFavorite: (title) {
                  onToggleFavorite(title);
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FavoritesPage(
                        recipes: recipes.where((r) => r['title'] != title).toList(),
                        onToggleFavorite: onToggleFavorite,
                      ),
                    ),
                  );
                },
              );
            },
          ),
  );
}

class FilteredRecipesPage extends StatelessWidget {
  final String filter;
  final List<Map<String, dynamic>> recipes;
  const FilteredRecipesPage({super.key, required this.filter, required this.recipes});

  @override
  Widget build(BuildContext context) {
    final filtered = recipes.where((r) => r['subcategory'] == filter).toList();
    final favorites = context.findAncestorStateOfType<_RecipesScreenState>()?._favorites ?? {};
    
    return Scaffold(
      appBar: AppBar(
        title: Text('${AppLocalizations.of(context).translate('recipes')} $filter'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.teal.shade700,
        elevation: 0,
      ),
      body: filtered.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 80, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text(
                    AppLocalizations.of(context).translate('no_recipes_category'),
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                mainAxisExtent: 300,
              ),
              itemCount: filtered.length,
              itemBuilder: (context, index) {
                final r = filtered[index];
                return _RecipeCard(
                  title: r['title'],
                  category: r['category'],
                  time: r['time'],
                  imagePath: r['imagePath'],
                  rating: r['rating'],
                  isFavorite: favorites.contains(r['title']),
                  onToggleFavorite: (title) => context.findAncestorStateOfType<_RecipesScreenState>()?._toggleFavorite(title),
                );
              },
            ),
    );
  }
}

class AllRecipesPage extends StatefulWidget {
  final List<Map<String, dynamic>> recipes;
  const AllRecipesPage({super.key, required this.recipes});

  @override
  State<AllRecipesPage> createState() => _AllRecipesPageState();
}

class _AllRecipesPageState extends State<AllRecipesPage> {
  String _selectedFilter = 'Todos';
  String _selectedCategory = 'Todos';
  bool _showFilters = true;

  final List<String> _filterOptions = ['Todos', 'Rápidos', 'Saludables', 'Creativas', 'Dulces'];
  final List<String> _categoryOptions = ['Todos', 'Sándwich', 'Snack', 'Bebida'];

  List<Map<String, dynamic>> get _filteredRecipes => widget.recipes.where((r) {
    final matchFilter = _selectedFilter == 'Todos' || r['subcategory'] == _selectedFilter;
    final matchCategory = _selectedCategory == 'Todos' || r['category'] == _selectedCategory;
    return matchFilter && matchCategory;
  }).toList();

  @override
  Widget build(BuildContext context) {
    final favorites = context.findAncestorStateOfType<_RecipesScreenState>()?._favorites ?? {};

    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).translate('all_recipes')),
        backgroundColor: Colors.white,
        foregroundColor: Colors.teal.shade700,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(_showFilters ? Icons.filter_list_rounded : Icons.filter_list_off, color: Colors.teal.shade700),
            onPressed: () => setState(() => _showFilters = !_showFilters),
          ),
        ],
      ),
      body: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: _showFilters ? 120 : 0,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        AppLocalizations.of(context).translate('filter_by_type'),
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                      ),
                      if (_selectedFilter != 'Todos' || _selectedCategory != 'Todos')
                        TextButton(
                          onPressed: () => setState(() { _selectedFilter = 'Todos'; _selectedCategory = 'Todos'; }),
                          child: Text(
                            AppLocalizations.of(context).translate('clear_filters'),
                            style: TextStyle(color: Colors.red.shade400, fontWeight: FontWeight.w600, fontSize: 12),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filterOptions.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final f = _filterOptions[index];
                        final selected = _selectedFilter == f;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedFilter = f),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: selected ? Colors.teal.shade700 : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(f, style: TextStyle(
                              color: selected ? Colors.white : Colors.grey.shade700,
                              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            )),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    AppLocalizations.of(context).translate('category'),
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categoryOptions.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final c = _categoryOptions[index];
                        final selected = _selectedCategory == c;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategory = c),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                            decoration: BoxDecoration(
                              color: selected ? Colors.orange.shade600 : Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(c, style: TextStyle(
                              color: selected ? Colors.white : Colors.grey.shade700,
                              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 12,
                            )),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade50,
              border: Border(bottom: BorderSide(color: Colors.grey.shade200, width: 1)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${_filteredRecipes.length} ${AppLocalizations.of(context).translate('recipes_found')}',
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
                ),
                if (_selectedFilter != 'Todos' || _selectedCategory != 'Todos')
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: Colors.teal.shade100, borderRadius: BorderRadius.circular(12)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.filter_alt, size: 14, color: Colors.teal.shade700),
                        const SizedBox(width: 4),
                        Text(
                          AppLocalizations.of(context).translate('active_filters'),
                          style: TextStyle(fontSize: 11, color: Colors.teal.shade700, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: _filteredRecipes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 80, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          AppLocalizations.of(context).translate('no_recipes_filters'),
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => setState(() { _selectedFilter = 'Todos'; _selectedCategory = 'Todos'; }),
                          child: Text(
                            AppLocalizations.of(context).translate('see_all_recipes'),
                            style: TextStyle(color: Colors.teal.shade700, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      mainAxisSpacing: 16,
                      crossAxisSpacing: 16,
                      mainAxisExtent: 300,
                    ),
                    itemCount: _filteredRecipes.length,
                    itemBuilder: (context, index) {
                      final r = _filteredRecipes[index];
                      return _RecipeCard(
                        title: r['title'],
                        category: r['category'],
                        time: r['time'],
                        imagePath: r['imagePath'],
                        rating: r['rating'],
                        isFavorite: favorites.contains(r['title']),
                        onToggleFavorite: (title) => context.findAncestorStateOfType<_RecipesScreenState>()?._toggleFavorite(title),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}