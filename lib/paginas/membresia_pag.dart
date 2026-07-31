import 'package:flutter/material.dart';
import 'payment_pag.dart';
import 'app_localizations.dart'; 

class MembresiaPage extends StatefulWidget {
  const MembresiaPage({super.key});

  @override
  State<MembresiaPage> createState() => _MembresiaPageState();
}

class _MembresiaPageState extends State<MembresiaPage> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  
  int _selectedPlan = 1;

  final List<Map<String, dynamic>> plans = [
    {
      'title': 'Mensual',
      'price': '9.90',
      'popular': false,
      'savings': null,
      'features': ['Flexibilidad total', 'Sin compromiso'],
    },
    {
      'title': 'Anual',
      'price': '99.90',
      'popular': true,
      'savings': 'Ahorra S/18.90',
      'features': ['Mejor costo-beneficio', 'Ahorro garantizado', 'Acceso prioritario'],
    },
    {
      'title': 'Semestral',
      'price': '50.90',
      'popular': false,
      'savings': 'Ahorra S/8.50',
      'features': ['Balance perfecto', 'Plan intermedio'],
    },
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final teal = const Color(0xFF00897B);

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200,
            floating: true,
            pinned: true,
            backgroundColor: Colors.white,
            foregroundColor: teal,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                AppLocalizations.of(context).translate('premium_title'),
                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 18),
              ),
              centerTitle: true,
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Colors.teal.shade50, Colors.teal.shade100.withOpacity(0.3)],
                      ),
                    ),
                  ),
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: Image.asset('assets/imagenes/logo.png', height: 70, width: 70),
                        ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 12),
                      // 🔥 TIRA ESTÁTICA (Sin animación, sin movimiento)
                      _buildOfferBanner(),
                      const SizedBox(height: 24),
                      _buildBenefits(teal),
                      const SizedBox(height: 32),
                      _buildPlansSection(teal),
                      const SizedBox(height: 24),
                      _buildFooter(),
                    ],
                  ),
                ),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  // 🔥 TIRA ESTÁTICA (Ahora es fija y no se mueve)
  Widget _buildOfferBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFD700), Color(0xFFFFA000), Color(0xFFFFD700)],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(color: Colors.amber.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 2)),
        ],
      ),
      child: const Center(
        child: Text(
          ' 🔥 ¡APROVECHA LAS OFERTAS! 🔥 ',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: Colors.white,
            fontSize: 14,
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.stars_rounded, color: Color(0xFF00897B), size: 28),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  AppLocalizations.of(context).translate('unlock_potential'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87, letterSpacing: -0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              AppLocalizations.of(context).translate('choose_plan'),
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBenefits(Color teal) {
    final benefits = [
      AppLocalizations.of(context).translate('custom_plans'),
      AppLocalizations.of(context).translate('premium_recipes'),
      AppLocalizations.of(context).translate('macro_tracking'),
      AppLocalizations.of(context).translate('shopping_lists'),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified_rounded, color: teal, size: 22),
              const SizedBox(width: 8),
              Text(
                AppLocalizations.of(context).translate('premium_benefits'),
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: benefits.map((text) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(Icons.check_circle_rounded, color: teal, size: 16),
                  const SizedBox(width: 12),
                  Text(text, style: const TextStyle(fontSize: 14, color: Colors.black87)),
                ],
              ),
            )).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPlansSection(Color teal) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.credit_card_rounded, color: Color(0xFF00897B), size: 22),
            const SizedBox(width: 8),
            Text(
              AppLocalizations.of(context).translate('choose_plan_label'),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(plans.length, (index) {
            final plan = plans[index];
            final isSelected = _selectedPlan == index;
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => _selectedPlan = index);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: EdgeInsets.only(right: index < 2 ? 8 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: teal,
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(color: Colors.grey.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2)),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: teal.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.star_rounded,
                          color: Color(0xFF00897B),
                          size: 20,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        plan['title'] as String,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (plan['popular'] as bool) ...[
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFC107),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            AppLocalizations.of(context).translate('most_popular'),
                            style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.black87),
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      Text(
                        'S/${plan['price']}',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      if (plan['savings'] != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          plan['savings'] as String,
                          style: TextStyle(fontSize: 8, color: Colors.green.shade700),
                        ),
                      ],
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 32,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => PaymentPage(
                                  plan: plan['title']!,
                                  price: double.parse(plan['price']!),
                                ),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isSelected ? teal : Colors.grey.shade200,
                            foregroundColor: isSelected ? Colors.white : Colors.black87,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            isSelected 
                              ? AppLocalizations.of(context).translate('choose')
                              : AppLocalizations.of(context).translate('select'),
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 16,
          runSpacing: 8,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.security_rounded, size: 16, color: Colors.grey.shade500),
              const SizedBox(width: 6),
              Text(
                AppLocalizations.of(context).translate('secure_payment'),
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
              ),
            ]),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.sync_rounded, size: 16, color: Colors.grey.shade500),
              const SizedBox(width: 6),
              Text(
                AppLocalizations.of(context).translate('easy_cancel'),
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
              ),
            ]),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          AppLocalizations.of(context).translate('privacy_policy'),
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade400, fontSize: 11),
        ),
        const SizedBox(height: 8),
        Text(
          AppLocalizations.of(context).translate('cancel_anytime'),
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
        ),
      ],
    );
  }
}