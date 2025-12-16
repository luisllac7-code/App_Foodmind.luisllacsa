import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  Future<bool> hasActiveSubscription() async {
    final user = _auth.currentUser;
    if (user == null) return false;

    final doc =
        await _firestore.collection('subscriptions').doc(user.uid).get();
    if (!doc.exists) return false;

    return doc.data()?['active'] ?? false;
  }

  void _processPayment() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isProcessing = true);

      final user = _auth.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Debes iniciar sesión primero')),
        );
        setState(() => _isProcessing = false);
        return;
      }

      bool activePlan = await hasActiveSubscription();
      if (activePlan) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Ya cuentas con una membresía activa. Cancela tu suscripción para cambiar de plan.')),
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
        const SnackBar(
            content: Text(
                '¡Pago exitoso! Vuelve a iniciar sesión para continuar.')),
      );

      await _auth.signOut();

      Navigator.pop(context);
    }
  }

  void _formatExpiry(String value) {
    if (value.length == 2 && !_expiryController.text.contains('/')) {
      _expiryController.text = "$value/";
      _expiryController.selection = TextSelection.fromPosition(
          TextPosition(offset: _expiryController.text.length));
    }
  }

  void _formatCardNumber(String value) {
    value = value.replaceAll(" ", "");

    String newValue = '';
    for (int i = 0; i < value.length; i++) {
      if (i % 4 == 0 && i != 0) newValue += " ";
      newValue += value[i];
    }

    _cardNumberController.value = TextEditingValue(
      text: newValue,
      selection: TextSelection.collapsed(offset: newValue.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final greenPrimary = Colors.green.shade600;
    final greenLight = Colors.green.shade100;

    return Scaffold(
      appBar: AppBar(
        title: Text('Pago ${widget.plan}'),
        centerTitle: true,
        backgroundColor: greenPrimary,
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
              
              // 🟩 TARJETA DE INFO VERDE
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: greenLight,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.green.shade200,
                        blurRadius: 8,
                        offset: const Offset(0, 4))
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Plan seleccionado",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: greenPrimary)),
                    Text(widget.plan,
                        style: TextStyle(
                            fontSize: 18,
                            color: Colors.green.shade900,
                            fontWeight: FontWeight.w500)),
                    const SizedBox(height: 10),
                    Text("Monto a pagar",
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: greenPrimary)),
                    Text("S/${widget.price}",
                        style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.green.shade800)),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              // BANCO
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: "Entidad bancaria",
                  prefixIcon: Icon(Icons.account_balance, color: greenPrimary),
                  border: OutlineInputBorder(
                    borderSide: BorderSide(color: greenPrimary),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: greenPrimary, width: 2),
                  ),
                ),
                items: const [
                  DropdownMenuItem(value: "BCP", child: Text("BCP")),
                  DropdownMenuItem(value: "BBVA", child: Text("BBVA")),
                  DropdownMenuItem(value: "Interbank", child: Text("Interbank")),
                  DropdownMenuItem(
                      value: "Scotiabank", child: Text("Scotiabank")),
                ],
                validator: (value) =>
                    value == null ? "Selecciona una entidad bancaria" : null,
                onChanged: (value) => setState(() => _selectedBank = value),
              ),

              const SizedBox(height: 18),

              // TARJETA
              TextFormField(
                controller: _cardNumberController,
                onChanged: _formatCardNumber,
                decoration: InputDecoration(
                  labelText: 'Número de tarjeta',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.credit_card, color: greenPrimary),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: greenPrimary, width: 2),
                  ),
                ),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value!.replaceAll(" ", "").length < 16
                        ? 'Tarjeta inválida'
                        : null,
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expiryController,
                      decoration: InputDecoration(
                        labelText: 'Vencimiento MM/AA',
                        border: const OutlineInputBorder(),
                        prefixIcon: Icon(Icons.date_range, color: greenPrimary),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: greenPrimary, width: 2),
                        ),
                      ),
                      onChanged: _formatExpiry,
                      keyboardType: TextInputType.number,
                      validator: (value) =>
                          value!.length != 5 ? 'Formato inválido' : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _cvcController,
                      decoration: InputDecoration(
                        labelText: 'CVC',
                        border: const OutlineInputBorder(),
                        prefixIcon: Icon(Icons.shield, color: greenPrimary),
                        focusedBorder: OutlineInputBorder(
                          borderSide:
                              BorderSide(color: greenPrimary, width: 2),
                        ),
                      ),
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      validator: (value) =>
                          value!.length < 3 ? 'CVC inválido' : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _cardHolderController,
                decoration: InputDecoration(
                  labelText: 'Nombre del titular',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person, color: greenPrimary),
                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: greenPrimary, width: 2),
                  ),
                ),
                validator: (value) => value!.isEmpty
                    ? 'Ingresa el nombre del titular'
                    : null,
              ),

              const SizedBox(height: 30),

              Center(
                child: _isProcessing
                    ? const CircularProgressIndicator()
                    : Container(
                        width: 230,
                        height: 52,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              Colors.green.shade600,
                              Colors.green.shade400
                            ],
                          ),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.green.shade300,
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
                            'Pagar S/${widget.price}',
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
