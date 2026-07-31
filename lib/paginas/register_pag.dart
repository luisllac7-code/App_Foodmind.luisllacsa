import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_pag.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> with SingleTickerProviderStateMixin {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController birthController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  bool isLoading = false;
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool acceptTerms = false;
  String? selectedCountry;
  
  String? nameError;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  final List<String> countries = [
    'Argentina', 'Bolivia', 'Brasil', 'Canadá', 'Chile', 'Colombia',
    'Costa Rica', 'Cuba', 'Ecuador', 'El Salvador', 'España', 'Estados Unidos',
    'Guatemala', 'Honduras', 'México', 'Nicaragua', 'Panamá', 'Paraguay',
    'Perú', 'Puerto Rico', 'República Dominicana', 'Uruguay', 'Venezuela',
    'Otro'
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.3, 1.0, curve: Curves.easeOut)),
    );
    
    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: const Interval(0.4, 1.0, curve: Curves.easeOut)),
    );
    
    _animationController.forward();
  }

  @override
  void dispose() {
    nameController.dispose();
    birthController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  bool get _isFormValid {
    final name = nameController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text;
    final confirm = confirmPasswordController.text;
    if (name.isEmpty || name.length < 3) return false;
    if (!RegExp(r'^[a-zA-ZáéíóúñÑ\s\-]+$').hasMatch(name)) return false;
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email)) return false;
    if (password.length < 6 || password != confirm) return false;
    if (birthController.text.isEmpty) return false;
    if (selectedCountry == null || selectedCountry!.isEmpty) return false;
    if (!acceptTerms) return false;
    return true;
  }

  String _getPasswordStrength(String password) {
    if (password.length < 6) return 'Débil';
    if (password.length < 8) return 'Media';
    if (password.contains(RegExp(r'[A-Z]')) && 
        password.contains(RegExp(r'[a-z]')) && 
        password.contains(RegExp(r'[0-9]'))) return 'Fuerte';
    return 'Media';
  }

  Color _getStrengthColor(String password) {
    final strength = _getPasswordStrength(password);
    if (strength == 'Fuerte') return Colors.green;
    if (strength == 'Media') return Colors.orange;
    return Colors.red;
  }

  Future<void> registerUser() async {
    setState(() { nameError = null; emailError = null; passwordError = null; confirmPasswordError = null; });

    final name = nameController.text.trim();
    if (name.isEmpty) { setState(() => nameError = 'El nombre es obligatorio'); return; }
    if (name.length < 3) { setState(() => nameError = 'Mínimo 3 caracteres'); return; }
    if (!RegExp(r'^[a-zA-ZáéíóúñÑ\s\-]+$').hasMatch(name)) {
      setState(() => nameError = 'Solo letras y espacios');
      return;
    }

    final email = emailController.text.trim();
    if (email.isEmpty) { setState(() => emailError = 'El correo es obligatorio'); return; }
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email)) {
      setState(() => emailError = 'Correo electrónico inválido');
      return;
    }

    final password = passwordController.text;
    if (password.isEmpty) { setState(() => passwordError = 'La contraseña es obligatoria'); return; }
    if (password.length < 6) { setState(() => passwordError = 'Mínimo 6 caracteres'); return; }

    final confirm = confirmPasswordController.text;
    if (confirm.isEmpty) { setState(() => confirmPasswordError = 'Confirma tu contraseña'); return; }
    if (password != confirm) { setState(() => confirmPasswordError = 'Las contraseñas no coinciden'); return; }

    if (birthController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona tu fecha de nacimiento')));
      return;
    }

    if (selectedCountry == null || selectedCountry!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Selecciona tu país de residencia')));
      return;
    }

    if (!acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Acepta los términos y condiciones')));
      return;
    }

    setState(() => isLoading = true);

    try {
      final user = await FirebaseAuth.instance.createUserWithEmailAndPassword(email: email, password: password);
      await FirebaseFirestore.instance.collection("usuarios").doc(user.user!.uid).set({
        "nombre": name,
        "fecha_nacimiento": birthController.text.trim(),
        "pais": selectedCountry,
        "email": email,
        "creado": DateTime.now(),
        "uid": user.user!.uid,
      });

            if (mounted) {
        // Diálogo de éxito profesional
        showDialog(
          context: context,
          barrierDismissible: false, // El usuario no puede cerrarlo tocando fuera
          builder: (BuildContext context) {
            return Dialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              elevation: 10,
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.all(20),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Icono de éxito grande y animado
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.green.shade50,
                      ),
                      child: const Icon(Icons.check_circle_rounded, color: Colors.green, size: 48),
                    ),
                    const SizedBox(height: 20),
                    
                    // Título
                    const Text(
                      '¡Registro exitoso!',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 10),
                    
                    // Mensaje
                    const Text(
                      'Tu cuenta ha sido creada correctamente. \nBienvenido a FoodMind.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Color(0xFF6B7280),
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 30),
                    
                    // Botón de acción
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          // Cerramos el diálogo y navegamos al Home
                          Navigator.of(context).pop(); 
                          Navigator.pushReplacement(
                            context, 
                            MaterialPageRoute(builder: (_) => const HomePage())
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.teal.shade700,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          'Continuar',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      }
    } on FirebaseAuthException catch (e) {
      setState(() {
        switch (e.code) {
          case 'email-already-in-use': emailError = 'Este correo ya está registrado'; break;
          case 'invalid-email': emailError = 'Formato de correo inválido'; break;
          case 'weak-password': emailError = 'Contraseña muy débil'; break;
          default: emailError = 'Error al registrarte. Inténtalo de nuevo';
        }
      });
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> selectBirthDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 18)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: ColorScheme.light(primary: Colors.teal.shade700, onPrimary: Colors.white),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => birthController.text = _formatDate(picked));
  }

  String _formatDate(DateTime date) {
    const months = ['Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun', 'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: true,
    body: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.teal.shade900, Colors.teal.shade700, Colors.teal.shade500, Colors.teal.shade300],
          stops: const [0.0, 0.3, 0.6, 1.0],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: MediaQuery.of(context).size.height - MediaQuery.of(context).padding.top - 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildHeader(),
                const SizedBox(height: 24),
                _buildForm(),
                const SizedBox(height: 16),
                _buildTermsCheckbox(),
                const SizedBox(height: 16),
                _buildRegisterButton(),
                const SizedBox(height: 16),
                _buildDivider(),
                const SizedBox(height: 8),
                _buildLoginButton(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildHeader() => SlideTransition(
    position: _slideAnimation,
    child: FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Crear Cuenta', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: -0.5)),
          const SizedBox(height: 8),
          Text('Completa tus datos para comenzar', style: TextStyle(fontSize: 16, color: Colors.white.withOpacity(0.8))),
        ],
      ),
    ),
  );

  Widget _buildForm() => SlideTransition(
    position: _slideAnimation,
    child: FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Sección: Datos personales
          _buildSectionTitle('Datos personales'),
          const SizedBox(height: 8),
          _buildTextField(controller: nameController, label: 'Nombre completo', icon: Icons.person_outline, errorText: nameError),
          const SizedBox(height: 12),
          _buildBirthDateField(),
          const SizedBox(height: 12),
          _buildCountryDropdown(),
          
          const SizedBox(height: 16),
          
          // Sección: Acceso
          _buildSectionTitle('Datos de acceso'),
          const SizedBox(height: 8),
          _buildTextField(controller: emailController, label: 'Correo electrónico', icon: Icons.email_outlined, errorText: emailError, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 12),
          _buildPasswordField(controller: passwordController, label: 'Contraseña', obscureText: obscurePassword, onToggle: () => setState(() => obscurePassword = !obscurePassword), errorText: passwordError),
          const SizedBox(height: 12),
          _buildPasswordField(controller: confirmPasswordController, label: 'Confirmar contraseña', obscureText: obscureConfirmPassword, onToggle: () => setState(() => obscureConfirmPassword = !obscureConfirmPassword), errorText: confirmPasswordError, isConfirm: true),
        ],
      ),
    ),
  );

  Widget _buildSectionTitle(String title) => Padding(
    padding: const EdgeInsets.only(bottom: 4),
    child: Text(
      title,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: Colors.white.withOpacity(0.6),
        letterSpacing: 1,
      ),
    ),
  );

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? errorText,
    TextInputType? keyboardType,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        textInputAction: TextInputAction.next,
        onChanged: (_) {
          if (errorText != null && errorText.isNotEmpty) {
            setState(() {
              if (controller == nameController) nameError = null;
              if (controller == emailController) emailError = null;
            });
          }
        },
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
          prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.6)),
          suffixIcon: controller.text.isNotEmpty && !hasError ? Icon(Icons.check_circle, color: Colors.green, size: 20) : null,
          errorText: hasError ? errorText : null,
          errorStyle: TextStyle(color: Colors.red.shade300),
          filled: true,
          fillColor: Colors.white.withOpacity(0.15),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.white, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.red.shade400, width: 2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.red.shade400, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildBirthDateField() => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
    ),
    child: TextField(
      controller: birthController,
      readOnly: true,
      onTap: selectBirthDate,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: 'Fecha de nacimiento',
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
        prefixIcon: Icon(Icons.calendar_today_outlined, color: Colors.white.withOpacity(0.6)),
        suffixIcon: birthController.text.isNotEmpty ? Icon(Icons.check_circle, color: Colors.green, size: 20) : null,
        filled: true,
        fillColor: Colors.white.withOpacity(0.15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
    ),
  );

  Widget _buildCountryDropdown() => Container(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(14),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
    ),
    child: DropdownButtonFormField<String>(
      value: selectedCountry,
      dropdownColor: Colors.teal.shade700,
      style: const TextStyle(color: Colors.white),
      hint: Text('Selecciona tu país', style: TextStyle(color: Colors.white.withOpacity(0.5))),
      decoration: InputDecoration(
        labelText: 'País de residencia',
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
        prefixIcon: Icon(Icons.public_outlined, color: Colors.white.withOpacity(0.6)),
        suffixIcon: selectedCountry != null ? Icon(Icons.check_circle, color: Colors.green, size: 20) : null,
        filled: true,
        fillColor: Colors.white.withOpacity(0.15),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      items: countries.map((p) => DropdownMenuItem(
        value: p,
        child: Text(p, style: const TextStyle(color: Colors.white)),
      )).toList(),
      onChanged: (value) => setState(() => selectedCountry = value),
    ),
  );

  Widget _buildTermsCheckbox() => SlideTransition(
    position: _slideAnimation,
    child: FadeTransition(
      opacity: _fadeAnimation,
      child: Row(
        children: [
          Checkbox(
            value: acceptTerms,
            onChanged: (v) => setState(() => acceptTerms = v ?? false),
            checkColor: Colors.white,
            activeColor: Colors.teal.shade700,
            side: BorderSide(color: Colors.white.withOpacity(0.5)),
          ),
          Expanded(
            child: Text(
              'Acepto los términos y condiciones',
              style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool obscureText,
    required VoidCallback onToggle,
    String? errorText,
    bool isConfirm = false,
  }) {
    final hasError = errorText != null && errorText.isNotEmpty;
    final password = controller.text;
    final strength = _getPasswordStrength(password);
    final strengthColor = _getStrengthColor(password);
    
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        obscuringCharacter: '•',
        enableSuggestions: false,
        autocorrect: false,
        textInputAction: isConfirm ? TextInputAction.done : TextInputAction.next,
        onChanged: (_) {
          if (errorText != null && errorText.isNotEmpty) {
            setState(() {
              if (controller == passwordController) passwordError = null;
              if (controller == confirmPasswordController) confirmPasswordError = null;
            });
          }
        },
        onSubmitted: (_) { if (isConfirm) registerUser(); },
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.white.withOpacity(0.8)),
          prefixIcon: Icon(Icons.lock_outline, color: Colors.white.withOpacity(0.6)),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (password.isNotEmpty && !isConfirm && !hasError)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Text(
                    strength,
                    style: TextStyle(fontSize: 10, color: strengthColor, fontWeight: FontWeight.w600),
                  ),
                ),
              IconButton(
                icon: Icon(obscureText ? Icons.visibility_off : Icons.visibility, color: Colors.white.withOpacity(0.6), size: 20),
                onPressed: onToggle,
              ),
              if (password.isNotEmpty)
                Icon(hasError ? Icons.error : Icons.check_circle,
                    color: hasError ? Colors.red.shade400 : Colors.green, size: 20),
              const SizedBox(width: 8),
            ],
          ),
          errorText: hasError ? errorText : null,
          errorStyle: TextStyle(color: Colors.red.shade300),
          filled: true,
          fillColor: Colors.white.withOpacity(0.15),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.2)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Colors.white, width: 2),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.red.shade400, width: 2),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.red.shade400, width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildRegisterButton() => SlideTransition(
    position: _slideAnimation,
    child: FadeTransition(
      opacity: _fadeAnimation,
      child: SizedBox(
        width: double.infinity,
        height: 55,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              if (!isLoading && _isFormValid)
                BoxShadow(color: Colors.white.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, 4)),
            ],
          ),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: Colors.teal.shade700,
              disabledBackgroundColor: Colors.white.withOpacity(0.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              elevation: 0,
            ),
            onPressed: isLoading ? null : registerUser,
            child: isLoading
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.teal.shade700),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text('Registrando...', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.teal.shade700)),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Crear cuenta', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Icon(Icons.arrow_forward_rounded, size: 22),
                    ],
                  ),
          ),
        ),
      ),
    ),
  );

  Widget _buildDivider() => FadeTransition(
    opacity: _fadeAnimation,
    child: Row(
      children: [
        Expanded(child: Divider(color: Colors.white.withOpacity(0.3), thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text('¿Ya tienes cuenta?', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 13)),
        ),
        Expanded(child: Divider(color: Colors.white.withOpacity(0.3), thickness: 1)),
      ],
    ),
  );

  Widget _buildLoginButton() => FadeTransition(
    opacity: _fadeAnimation,
    child: TextButton(
      onPressed: () => Navigator.of(context).pop(),
      child: Text('Inicia sesión', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
    ),
  );
}