import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'app_localizations.dart'; 
class PaymentPage extends StatefulWidget {
  final String plan;
  final double price;

  const PaymentPage({super.key, required this.plan, required this.price});

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  final _formKey = GlobalKey<FormState>();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvcController = TextEditingController();
  final TextEditingController _cardHolderController = TextEditingController();

  bool _isProcessing = false;
  String? _selectedBank;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final Map<String, Map<String, dynamic>> planDetails = {
    'Mensual': {
      'features': ['Flexibilidad total', 'Sin compromiso', 'Ideal para probar'],
      'savings': null,
    },
    'Anual': {
      'features': ['Mejor relación costo-beneficio', 'Ahorro garantizado', 'Acceso prioritario'],
      'savings': 'Ahorra S/18.90',
    },
    'Semestral': {
      'features': ['Balance perfecto', 'Plan intermedio', 'Flexibilidad a medio plazo'],
      'savings': 'Ahorra S/8.50',
    },
  };

  Future<bool> hasActiveSubscription() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final doc = await _firestore.collection('subscriptions').doc(user.uid).get();
    if (!doc.exists) return false;

    return doc.data()?['active'] ?? false;
  }

  void _processPayment() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isProcessing = true);

      final user = _auth.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).translate('login_required'))),
        );
        setState(() => _isProcessing = false);
        return;
      }

      bool activePlan = await hasActiveSubscription();
      if (activePlan) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(AppLocalizations.of(context).translate('active_subscription_error'))),
        );
        setState(() => _isProcessing = false);
        return;
      }

      await Future.delayed(const Duration(seconds: 2));

      await _firestore.collection('subscriptions').doc(user.uid).set({
        'plan': widget.plan,
        'price': widget.price,
        'active': true,
        'bank': _selectedBank,
        'timestamp': FieldValue.serverTimestamp(),
        'card_holder': _cardHolderController.text,
      });

      setState(() => _isProcessing = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context).translate('payment_success'))),
      );

      await _auth.signOut();

      Navigator.pop(context);
    }
  }

  void _formatCardNumber(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
    final buffer = StringBuffer();
    for (int i = 0; i < cleaned.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(cleaned[i]);
    }
    final formatted = buffer.toString();
    if (formatted != _cardNumberController.text) {
      _cardNumberController.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  String? _validateExpiry(String? value) {
    if (value == null || value.isEmpty) return AppLocalizations.of(context).translate('required_field');
    final clean = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (clean.length != 4) return AppLocalizations.of(context).translate('invalid_format');
    
    final month = int.tryParse(clean.substring(0, 2)) ?? 0;
    final year = int.tryParse(clean.substring(2, 4)) ?? 0;
    final now = DateTime.now();
    final expiryDate = DateTime(2000 + year, month);
    
    if (month < 1 || month > 12) return AppLocalizations.of(context).translate('invalid_month');
    if (expiryDate.isBefore(DateTime(now.year, now.month))) {
      return AppLocalizations.of(context).translate('card_expired');
    }
    return null;
  }

  void _formatExpiry(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.length == 2 && !_expiryController.text.contains('/')) {
      _expiryController.value = TextEditingValue(
        text: '$cleaned/',
        selection: const TextSelection.collapsed(offset: 3),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF00897B); 
    final Color lightColor = const Color(0xFFE0F2F1);  

    final details = planDetails[widget.plan]!;

    return Scaffold(
      appBar: AppBar(
        title: Text('${AppLocalizations.of(context).translate('payment_for')} ${widget.plan}'),
        centerTitle: true,
        backgroundColor: primaryColor,
        elevation: 2,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: lightColor,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: primaryColor.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppLocalizations.of(context).translate('selected_plan'),
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: primaryColor)),
                    Text(widget.plan,
                        style: TextStyle(
                            fontSize: 18,
                            color: primaryColor.withOpacity(0.8),
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 10),
                    Text(AppLocalizations.of(context).translate('amount_to_pay'),
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: primaryColor)),
                    Text("S/${widget.price}",
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: primaryColor)),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: primaryColor.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.grey.withOpacity(0.05),
                        blurRadius: 8,
                        offset: const Offset(0, 2))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.stars_rounded, color: primaryColor, size: 20),
                        const SizedBox(width: 8),
                        Text(AppLocalizations.of(context).translate('plan_benefits'), 
                            style: TextStyle(
                                fontSize: 15, 
                                fontWeight: FontWeight.bold, 
                                color: Colors.black87)),
                      ],
                    ),
                    const Divider(height: 20),
                    ...(details['features'] as List<String>).map((feature) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_circle_rounded, color: primaryColor, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              feature,
                              style: const TextStyle(fontSize: 14, color: Colors.black87),
                            ),
                          ),
                        ],
                      ),
                    )).toList(),
                    
                    if (details['savings'] != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: lightColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: primaryColor.withOpacity(0.2)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.savings_rounded, size: 16, color: primaryColor),
                            const SizedBox(width: 6),
                            Text(
                              details['savings']!,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: primaryColor),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 22),

              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('bank_entity'),
                  prefixIcon: Icon(Icons.account_balance, color: primaryColor),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.grey.shade400),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: "BCP", child: Text("BCP")),
                  DropdownMenuItem(value: "BBVA", child: Text("BBVA")),
                  DropdownMenuItem(value: "Interbank", child: Text("Interbank")),
                  DropdownMenuItem(value: "Scotiabank", child: Text("Scotiabank")),
                ],
                validator: (value) => value == null ? AppLocalizations.of(context).translate('select_bank') : null,
                onChanged: (value) => setState(() => _selectedBank = value),
              ),

              const SizedBox(height: 18),

              TextFormField(
                controller: _cardNumberController,
                onChanged: _formatCardNumber,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('card_number'),
                  hintText: '1234 5678 9012 3456',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.credit_card, color: primaryColor),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                  counterText: '',
                ),
                keyboardType: TextInputType.number,
                maxLength: 19,
                validator: (value) {
                  final clean = value?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
                  if (clean.length != 16) return AppLocalizations.of(context).translate('invalid_card');
                  return null;
                },
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiryController,
                      decoration: InputDecoration(
                        labelText: AppLocalizations.of(context).translate('expiry_date'),
                        hintText: '12/26',
                        border: const OutlineInputBorder(),
                        prefixIcon: Icon(Icons.date_range, color: primaryColor),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                        counterText: '',
                      ),
                      onChanged: _formatExpiry,
                      keyboardType: TextInputType.number,
                      maxLength: 5,
                      validator: _validateExpiry,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _cvcController,
                      decoration: InputDecoration(
                        labelText: 'CVC',
                        hintText: '123',
                        border: const OutlineInputBorder(),
                        prefixIcon: Icon(Icons.shield, color: primaryColor),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: primaryColor, width: 2),
                        ),
                        counterText: '',
                      ),
                      keyboardType: TextInputType.number,
                      maxLength: 3,
                      obscureText: true,
                      validator: (value) => (value == null || value.length != 3) ? AppLocalizations.of(context).translate('invalid_cvc') : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _cardHolderController,
                decoration: InputDecoration(
                  labelText: AppLocalizations.of(context).translate('card_holder'),
                  hintText: 'Juan Pérez',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person, color: primaryColor),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: primaryColor, width: 2),
                  ),
                ),
                validator: (value) => value!.trim().isEmpty ? AppLocalizations.of(context).translate('required_card_holder') : null,
              ),

              const SizedBox(height: 30),

              Center(
                child: _isProcessing
                    ? const CircularProgressIndicator(color: Color(0xFF00897B)) 
                    : Container(
                        width: 230,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primaryColor, const Color(0xFF26A69A)], 
                          ),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 4),
                            )
                          ],
                        ),
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          onPressed: _processPayment,
                          child: Text(
                            '${AppLocalizations.of(context).translate('pay')} S/${widget.price}',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                        ),
                      ),
              )
            ],
          ),
        ),
      ),
    );
  }
}