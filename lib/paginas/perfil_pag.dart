import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_pag.dart';
import 'membresia_pag.dart';

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  User? usuario = FirebaseAuth.instance.currentUser;
  File? _fotoPerfil;

  // 📸 Seleccionar imagen desde galería y subirla
  Future<void> _cambiarFoto() async {
    final picker = ImagePicker();
    try {
      final XFile? imagen = await picker.pickImage(source: ImageSource.gallery);

      if (imagen != null) {
        File file = File(imagen.path);
        setState(() => _fotoPerfil = file);

        if (usuario == null) return;

        ScaffoldMessenger.of(context).showSnackBar(
           const SnackBar(content: Text('Subiendo imagen... (Intentando conexión)')),
        );

        String? downloadUrl;
        
        // Estrategia de intento: 1. Default, 2. Fallback Bucket
        try {
          // Intento 1: Configuración por defecto
          downloadUrl = await _subirYObtenerUrl(file, null);
        } catch (e) {
          debugPrint('Fallo bucket por defecto: $e');
          // Intento 2: Bucket alternativo común (gs://[projectId].appspot.com)
          try {
             const fallbackBucket = 'gs://flutterapp-2de7f.appspot.com';
             ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Probando servidor alternativo...')),
             );
             downloadUrl = await _subirYObtenerUrl(file, fallbackBucket);
          } catch (e2) {
             throw '$e (Principal) | $e2 (Alternativo). Es probable que Storage no esté habilitado en la consola de Firebase.';
          }
        }

        if (downloadUrl != null) {
          // Actualizar perfil
          await usuario!.updatePhotoURL(downloadUrl);

          await FirebaseFirestore.instance
              .collection('usuarios')
              .doc(usuario!.uid)
              .update({'foto_url': downloadUrl});
              
          await usuario!.reload();
          setState(() {
            usuario = FirebaseAuth.instance.currentUser;
          });

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
               const SnackBar(content: Text('¡ÉXITO! Foto guardada.')),
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Error de Conexión'),
            content: Text('No pudimos conectar con el servidor de imágenes.\n\nDetalle técnico:\n$e'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))
            ],
          ),
        );
      }
    }
  }

  Future<String> _subirYObtenerUrl(File file, String? bucketUrl) async {
    FirebaseStorage storage;
    if (bucketUrl != null) {
      storage = FirebaseStorage.instanceFor(bucket: bucketUrl);
    } else {
      storage = FirebaseStorage.instance;
    }

    final storageRef = storage
        .ref()
        .child('perfiles')
        .child('${usuario!.uid}.jpg');

    try {
      await storageRef.putFile(file);
    } catch (e) {
       // Si falla putFile, intentamos putData como último recurso en este bucket
       try {
         final bytes = await file.readAsBytes();
         await storageRef.putData(bytes);
       } catch (innerE) {
         rethrow; // Si ambos fallan, lanzamos error para probar el siguiente bucket
       }
    }

    return await storageRef.getDownloadURL();
  }

  // 🚪 Cerrar sesión
  Future<void> cerrarSesion() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Perfil'),
        backgroundColor: teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // --------------------------
            // 🖼 FOTO DE PERFIL
            // --------------------------
            Center(
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Colors.teal, Colors.teal.shade200],
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 55,
                      backgroundColor: Colors.white,
                      backgroundImage: _fotoPerfil != null
                          ? FileImage(_fotoPerfil!)
                          : (usuario?.photoURL != null
                              ? NetworkImage(usuario!.photoURL!) as ImageProvider
                              : null),
                      child: (_fotoPerfil == null && usuario?.photoURL == null)
                          ? const Icon(Icons.person,
                              size: 60, color: Colors.teal)
                          : null,
                    ),
                  ),

                  //  EDITAR FOTO
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _cambiarFoto,
                      child: CircleAvatar(
                        radius: 20,
                        backgroundColor: teal,
                        child: const Icon(Icons.edit,
                            color: Colors.white, size: 20),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // EMAIL DEL USUARIO
            Text(
              usuario?.email ?? 'Usuario desconocido',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 40),

            // --------------------------
            // 🔖 SECCIÓN DE OPCIONES
            // --------------------------
            _tituloSeccion("Opciones"),

            _itemOpcion(
              icon: Icons.workspace_premium,
              color: Colors.orange,
              titulo: "FoodMind Premium",
              subtitulo: "Mejora tu experiencia con funciones exclusivas",
              accion: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MembresiaPage()),
                );
              },
            ),

            _itemOpcion(
              icon: Icons.payment,
              color: Colors.green,
              titulo: "Métodos de pago",
              subtitulo: "Administra tus tarjetas guardadas",
            ),

            _itemOpcion(
              icon: Icons.history,
              color: Colors.blueGrey,
              titulo: "Historial de pedidos",
              subtitulo: "Revisa tus órdenes anteriores",
            ),

            _itemOpcion(
              icon: Icons.language,
              color: Colors.purple,
              titulo: "Idioma",
              subtitulo: "Cambiar idioma de la aplicación",
            ),

            _itemOpcion(
              icon: Icons.help_center,
              color: Colors.indigo,
              titulo: "Centro de ayuda",
              subtitulo: "Preguntas frecuentes y soporte",
            ),

            _itemOpcion(
              icon: Icons.lock,
              color: Colors.redAccent,
              titulo: "Privacidad y seguridad",
              subtitulo: "Controla permisos y seguridad",
            ),

            _itemOpcion(
              icon: Icons.info_outline,
              color: Colors.teal,
              titulo: "Información de la cuenta",
              subtitulo: "Datos personales y ajustes",
            ),

            const SizedBox(height: 25),

            // --------------------------
            // 🚪 BOTÓN CERRAR SESIÓN
            // --------------------------
            ElevatedButton.icon(
              onPressed: cerrarSesion,
              icon: const Icon(Icons.logout),
              label: const Text('Cerrar sesión'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------
  // Widgets reutilizables
  // --------------------------

  Widget _tituloSeccion(String titulo) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(
          titulo,
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _itemOpcion({
    required IconData icon,
    required Color color,
    required String titulo,
    required String subtitulo,
    VoidCallback? accion,
  }) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 2,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(titulo,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitulo),
        trailing: const Icon(Icons.chevron_right),
        onTap: accion,
      ),
    );
  }
}
