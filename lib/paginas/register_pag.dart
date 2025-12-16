import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home_pag.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Controladores
  final TextEditingController nameController = TextEditingController();
  final TextEditingController birthController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool isLoading = false;



 Future<void> registerUser() async {
  if (passwordController.text.trim() !=
      confirmPasswordController.text.trim()) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Las contraseñas no coinciden"),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  // 🔥 VALIDACIÓN DE EDAD
  final edad = int.tryParse(ageController.text.trim());

  if (edad == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("La edad debe ser un número válido"),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  if (edad < 12 || edad > 120) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Ingresa una edad válida (entre 12 y 120 años)"),
        backgroundColor: Colors.red,
      ),
    );
    return;
  }

  setState(() => isLoading = true);

    try {
      final userCredential =
          await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      await FirebaseFirestore.instance
          .collection("usuarios")
          .doc(userCredential.user!.uid)
          .set({
        "nombre": nameController.text.trim(),
        "fecha_nacimiento": birthController.text.trim(),
        "pais": countryController.text.trim(),
        "edad": ageController.text.trim(),
        "email": emailController.text.trim(),
        "creado": DateTime.now(),
      });

      // Mensaje de éxito
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Registro exitoso :d"),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      await Future.delayed(const Duration(seconds: 1));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    } on FirebaseAuthException catch (e) {
      String message = '';

      switch (e.code) {
        case 'email-already-in-use':
          message = 'Este correo ya está en uso';
          break;
        case 'invalid-email':
          message = 'Correo inválido';
          break;
        case 'weak-password':
          message = 'La contraseña es muy débil';
          break;
        default:
          message = 'Error al registrarte';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error desconocido')),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  
  Future<void> selectBirthDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: "Selecciona tu fecha de nacimiento",
    );

    if (pickedDate != null) {
      setState(() {
        birthController.text =
            "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(title: const Text('Registro')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre completo'),
            ),
            const SizedBox(height: 10),

            
            TextField(
              controller: birthController,
              readOnly: true, // Importante para abrir el calendario
              decoration: const InputDecoration(
                labelText: 'Fecha de nacimiento',
                suffixIcon: Icon(Icons.calendar_month),
              ),
              onTap: selectBirthDate,
            ),
            const SizedBox(height: 10),

            TextField(
              controller: countryController,
              decoration: const InputDecoration(labelText: 'País'),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Edad'),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: 'Correo'),
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 10),

            TextField(
  controller: passwordController,
  obscureText: true,
  obscuringCharacter: '•',
  enableSuggestions: false,
  autocorrect: false,
  decoration: const InputDecoration(
    labelText: 'Contraseña',
  ),
),
SizedBox(height: 10),

           TextField(
  controller: confirmPasswordController,
  obscureText: true,
  obscuringCharacter: '•',
  enableSuggestions: false,
  autocorrect: false,
  decoration: const InputDecoration(
    labelText: 'Confirmar contraseña',
  ),
),
SizedBox(height: 20),


            isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: registerUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: const Text(
                      'Registrarse',
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
          ],
        ),
      ),
    );
  }
}
