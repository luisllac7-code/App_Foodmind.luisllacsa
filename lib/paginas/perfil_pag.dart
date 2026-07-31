import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../main.dart';
import 'login_pag.dart';
import 'membresia_pag.dart';
import 'pedidos_pag.dart';
import 'app_localizations.dart'; // 👈 IMPORTANTE: Agregamos el sistema de traducciones

class PerfilPage extends StatefulWidget {
  const PerfilPage({super.key});

  @override
  State<PerfilPage> createState() => _PerfilPageState();
}

class _PerfilPageState extends State<PerfilPage> {
  User? usuario = FirebaseAuth.instance.currentUser;
  File? _fotoPerfil;
  bool _isLoading = false;
  Map<String, dynamic>? _userData;
  String _selectedLanguage = 'es';

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _cargarDatosUsuario();
    _cargarIdiomaGuardado(); 
  }

  Future<void> _cargarIdiomaGuardado() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _selectedLanguage = prefs.getString('idioma') ?? 'es';
      });
    } catch (e) {
      debugPrint('Error cargando idioma: $e');
    }
  }

  Future<void> _cargarDatosUsuario() async {
    if (usuario == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(usuario!.uid)
          .get();
      if (doc.exists) {
        setState(() {
          _userData = doc.data();
          _nombreController.text = _userData?['nombre'] ?? usuario?.displayName ?? '';
          _telefonoController.text = _userData?['telefono'] ?? '';
        });
      }
    } catch (e) {
      debugPrint('Error cargando datos: $e');
    }
  }

  Future<void> _cambiarFoto() async {
    final picker = ImagePicker();
    try {
      final XFile? imagen = await picker.pickImage(source: ImageSource.gallery);
      if (imagen != null) {
        final bytes = await imagen.readAsBytes();
        setState(() => _fotoPerfil = File(imagen.path));
        if (usuario == null) return;
        _mostrarSnackBar(
          AppLocalizations.of(context).translate('uploading_image'),
          isSuccess: false
        );

        String? downloadUrl;
        try {
          final storageRef = FirebaseStorage.instance
              .ref()
              .child('usuarios') 
              .child(usuario!.uid)
              .child('perfil.jpg');
          await storageRef.putData(bytes);
          downloadUrl = await storageRef.getDownloadURL();
        } catch (e) {
          String errorMsg = e.toString();
          debugPrint('ERROR DE FIREBASE STORAGE: $errorMsg');
          if (errorMsg.contains('does not have a default bucket') || errorMsg.contains('Bucket not found')) {
            throw Exception('FALTA_CONFIGURACION: Ve a la consola de Firebase y activa el Storage en el plan Spark.');
          } else {
            throw Exception('Error al subir: $errorMsg');
          }
        }

        if (downloadUrl != null) {
          try { await usuario!.updatePhotoURL(downloadUrl); } catch (_) {}
          await FirebaseFirestore.instance
              .collection('usuarios')
              .doc(usuario!.uid)
              .update({'foto_url': downloadUrl});
          await usuario!.reload();
          setState(() { usuario = FirebaseAuth.instance.currentUser; });
          if (mounted) {
            _mostrarSnackBar(
              AppLocalizations.of(context).translate('image_updated'),
              isSuccess: true
            );
          }
        }
      }
    } catch (e) {
      if (mounted) {
        String errorMsg = e.toString();
        if (errorMsg.contains('FALTA_CONFIGURACION')) {
          _mostrarDialogoError(
            '⚠️ PROBLEMA DE CONFIGURACIÓN ⚠️\n\n'
            'El Storage de Firebase no está activado.\n\n'
            '1. Ve a la CONSOLA DE FIREBASE.\n'
            '2. Haz clic en "Storage" (menú izquierdo).\n'
            '3. Dale clic a "Actualizar proyecto" y elige el plan SPARK (Gratis).\n'
            '4. Vuelve a la app y prueba de nuevo.'
          );
        } else {
          _mostrarDialogoError(e.toString());
        }
      }
    }
  }

  Future<void> _editarPerfil() async {
    final formKey = GlobalKey<FormState>();
    String nombre = _nombreController.text;
    String telefono = _telefonoController.text;
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 24,
            left: 24,
            right: 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  AppLocalizations.of(context).translate('edit_profile'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _nombreController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).translate('full_name'),
                    prefixIcon: const Icon(Icons.person),
                    border: const OutlineInputBorder(),
                  ),
                  validator: (v) => v?.isEmpty == true ? 'Ingresa tu nombre' : null,
                  onSaved: (v) => nombre = v!,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _telefonoController,
                  decoration: InputDecoration(
                    labelText: AppLocalizations.of(context).translate('phone'),
                    prefixIcon: const Icon(Icons.phone),
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.phone,
                  onSaved: (v) => telefono = v!,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (formKey.currentState!.validate()) {
                        formKey.currentState!.save();
                        Navigator.pop(context);
                        try {
                          setState(() => _isLoading = true);
                          await FirebaseFirestore.instance
                              .collection('usuarios')
                              .doc(usuario!.uid)
                              .set({
                            'nombre': nombre,
                            'telefono': telefono,
                            'email': usuario?.email,
                            'actualizado_en': FieldValue.serverTimestamp(),
                          }, SetOptions(merge: true));
                          await usuario!.updateDisplayName(nombre);
                          await usuario!.reload();
                          setState(() {
                            usuario = FirebaseAuth.instance.currentUser;
                            _userData?['nombre'] = nombre;
                            _userData?['telefono'] = telefono;
                          });
                          if (mounted) {
                            _mostrarSnackBar(
                              AppLocalizations.of(context).translate('profile_updated'),
                              isSuccess: true
                            );
                          }
                        } catch (e) {
                          _mostrarDialogoError('Error al actualizar: $e');
                        } finally {
                          setState(() => _isLoading = false);
                        }
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      AppLocalizations.of(context).translate('save_changes'),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _cambiarIdioma() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(context).translate('language'),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildIdiomaOption(
              AppLocalizations.of(context).translate('spanish'),
              '🇪🇸', 'es', _selectedLanguage == 'es'
            ),
            _buildIdiomaOption(
              AppLocalizations.of(context).translate('english'),
              '🇺🇸', 'en', _selectedLanguage == 'en'
            ),
            _buildIdiomaOption(
              AppLocalizations.of(context).translate('portuguese'),
              '🇧🇷', 'pt', _selectedLanguage == 'pt'
            ),
            _buildIdiomaOption(
              AppLocalizations.of(context).translate('french'),
              '🇫🇷', 'fr', _selectedLanguage == 'fr'
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIdiomaOption(String idioma, String bandera, String code, bool seleccionado) {
    return ListTile(
      leading: Text(bandera, style: const TextStyle(fontSize: 28)),
      title: Text(idioma),
      trailing: seleccionado ? Icon(Icons.check_circle, color: Colors.teal) : null,
      onTap: () async {
        Navigator.pop(context);
        await _guardarIdioma(code);
      },
    );
  }

  Future<void> _guardarIdioma(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('idioma', code);
    if (context.mounted) {
      final localeNotifier = Provider.of<LocaleNotifier>(context, listen: false);
      localeNotifier.changeLocale(Locale(code));
    }
    setState(() {
      _selectedLanguage = code;
    });
    _mostrarSnackBar(
      '${AppLocalizations.of(context).translate('language_changed')} ${_getNombreIdioma(code)}',
      isSuccess: true,
    );
  }

  String _getNombreIdioma(String code) {
    switch (code) {
      case 'es': return AppLocalizations.of(context).translate('spanish');
      case 'en': return AppLocalizations.of(context).translate('english');
      case 'pt': return AppLocalizations.of(context).translate('portuguese');
      case 'fr': return AppLocalizations.of(context).translate('french');
      default: return 'Español';
    }
  }

  void _irACentroAyuda() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(context).translate('help_center'),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildAyudaItem(
              icon: Icons.question_answer,
              titulo: AppLocalizations.of(context).translate('help_center'),
              descripcion: AppLocalizations.of(context).translate('help_center_subtitle'),
              onTap: () {
                Navigator.pop(context);
                _mostrarSnackBar('Abriendo preguntas frecuentes...', isSuccess: false);
              },
            ),
            _buildAyudaItem(
              icon: Icons.support_agent,
              titulo: AppLocalizations.of(context).translate('help_center'),
              descripcion: AppLocalizations.of(context).translate('help_center_subtitle'),
              onTap: () {
                Navigator.pop(context);
                _mostrarSnackBar('Abriendo correo de soporte...', isSuccess: false);
              },
            ),
            _buildAyudaItem(
              icon: Icons.bug_report,
              titulo: AppLocalizations.of(context).translate('help_center'),
              descripcion: AppLocalizations.of(context).translate('help_center_subtitle'),
              onTap: () {
                Navigator.pop(context);
                _mostrarSnackBar('Abriendo formulario de reporte...', isSuccess: false);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context).translate('cancel'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAyudaItem({
    required IconData icon,
    required String titulo,
    required String descripcion,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: Colors.teal.withOpacity(0.1),
        child: Icon(icon, color: Colors.teal, size: 20),
      ),
      title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(descripcion, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
      onTap: onTap,
    );
  }

  void _irAPrivacidad() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            bool notificaciones = true;
            bool modoOscuro = false;
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppLocalizations.of(context).translate('privacy_security'),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    title: Text(
                      AppLocalizations.of(context).translate('privacy_security'),
                    ),
                    subtitle: Text(
                      AppLocalizations.of(context).translate('privacy_security_subtitle'),
                    ),
                    value: notificaciones,
                    onChanged: (value) async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('notificaciones', value);
                      setModalState(() => notificaciones = value);
                      _mostrarSnackBar(
                        value ? 'Notificaciones activadas' : 'Notificaciones desactivadas',
                        isSuccess: true,
                      );
                    },
                    activeColor: Colors.teal,
                  ),
                  SwitchListTile(
                    title: const Text('Modo oscuro'),
                    subtitle: const Text('Cambiar tema de la aplicación'),
                    value: modoOscuro,
                    onChanged: (value) async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setBool('modo_oscuro', value);
                      setModalState(() => modoOscuro = value);
                      _mostrarSnackBar(
                        value ? 'Modo oscuro activado' : 'Modo claro activado',
                        isSuccess: true,
                      );
                    },
                    activeColor: Colors.teal,
                  ),
                  const Divider(),
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.red.withOpacity(0.1),
                      child: const Icon(Icons.delete_forever, color: Colors.red),
                    ),
                    title: const Text('Eliminar cuenta', style: TextStyle(color: Colors.red)),
                    subtitle: const Text('Esta acción no se puede deshacer'),
                    onTap: () {
                      Navigator.pop(context);
                      _mostrarDialogoConfirmacion(
                        titulo: 'Eliminar cuenta',
                        mensaje: '¿Estás seguro de que deseas eliminar tu cuenta permanentemente?',
                        onConfirm: () async {
                          try {
                            setState(() => _isLoading = true);
                            await FirebaseFirestore.instance
                                .collection('usuarios')
                                .doc(usuario!.uid)
                                .delete();
                            await usuario!.delete();
                            if (mounted) {
                              _mostrarSnackBar('Cuenta eliminada', isSuccess: true);
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => const LoginPage()),
                              );
                            }
                          } catch (e) {
                            _mostrarDialogoError('Error al eliminar cuenta: $e');
                          } finally {
                            setState(() => _isLoading = false);
                          }
                        },
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _irAInformacionCuenta() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                AppLocalizations.of(context).translate('account_info'),
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              _buildInfoCuenta(
                icon: Icons.person,
                label: 'Nombre',
                value: _userData?['nombre'] ?? usuario?.displayName ?? 'No disponible',
              ),
              _buildInfoCuenta(
                icon: Icons.email,
                label: 'Correo electrónico',
                value: usuario?.email ?? 'No disponible',
              ),
              _buildInfoCuenta(
                icon: Icons.phone,
                label: 'Teléfono',
                value: _userData?['telefono'] ?? 'No disponible',
              ),
              _buildInfoCuenta(
                icon: Icons.badge,
                label: 'UID',
                value: usuario?.uid ?? 'No disponible',
              ),
              _buildInfoCuenta(
                icon: Icons.verified,
                label: 'Verificado',
                value: usuario?.emailVerified == true ? '✅ Sí' : '❌ No',
              ),
              _buildInfoCuenta(
                icon: Icons.calendar_today,
                label: 'Miembro desde',
                value: _userData?['creado_en'] != null 
                    ? DateFormat('dd/MM/yyyy').format(
                        (_userData!['creado_en'] as Timestamp).toDate()
                      )
                    : 'No disponible',
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _editarPerfil();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context).translate('edit_profile'),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoCuenta({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: Colors.teal.withOpacity(0.1),
            child: Icon(icon, color: Colors.teal, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _irAMetodosPago() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            List<Map<String, dynamic>> tarjetasSimuladas = [
              {'id': '1', 'nombre': 'Visa **** 4242', 'icon': Icons.credit_card, 'principal': true},
              {'id': '2', 'nombre': 'Mastercard **** 1234', 'icon': Icons.credit_card, 'principal': false},
              {'id': '3', 'nombre': 'American Express **** 5678', 'icon': Icons.credit_card, 'principal': false},
            ];

            return Container(
              padding: const EdgeInsets.all(24),
              height: 450,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    AppLocalizations.of(context).translate('payment_methods'),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'SIMULACIÓN - Los datos no se guardan',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: ListView.builder(
                      itemCount: tarjetasSimuladas.length,
                      itemBuilder: (context, index) {
                        final tarjeta = tarjetasSimuladas[index];
                        return ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.teal.withOpacity(0.1),
                            child: Icon(tarjeta['icon'], color: Colors.teal),
                          ),
                          title: Text(tarjeta['nombre']),
                          trailing: tarjeta['principal'] == true
                              ? Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.teal.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'Principal',
                                    style: TextStyle(
                                      color: Colors.teal.shade700,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                )
                              : IconButton(
                                  icon: Icon(Icons.more_vert, color: Colors.grey.shade400),
                                  onPressed: () {
                                    setModalState(() {
                                      tarjetasSimuladas.removeAt(index);
                                    });
                                    _mostrarSnackBar('Tarjeta eliminada (simulación)', isSuccess: false);
                                  },
                                ),
                          onTap: () {
                            if (tarjeta['principal'] != true) {
                              setModalState(() {
                                for (var t in tarjetasSimuladas) {
                                  t['principal'] = false;
                                }
                                tarjeta['principal'] = true;
                              });
                              _mostrarSnackBar(
                                '${tarjeta['nombre']} establecida como principal (simulación)',
                                isSuccess: true,
                              );
                            }
                          },
                        );
                      },
                    ),
                  ),
                  const Divider(),
                  ElevatedButton.icon(
                    onPressed: () {
                      _mostrarSnackBar('Función en desarrollo (simulación)', isSuccess: false);
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Agregar nuevo método (simulado)'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 48),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _cerrarSesion() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          AppLocalizations.of(context).translate('logout'),
        ),
        content: Text(
          AppLocalizations.of(context).translate('logout'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              AppLocalizations.of(context).translate('cancel'),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: Text(
              AppLocalizations.of(context).translate('logout'),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() => _isLoading = true);
      await FirebaseAuth.instance.signOut();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
        );
      }
    }
  }

  void _mostrarSnackBar(String mensaje, {required bool isSuccess}) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle_outline : Icons.info_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(mensaje)),
          ],
        ),
        backgroundColor: isSuccess ? Colors.teal.shade700 : Colors.grey.shade800,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _mostrarDialogoError(String error) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Error'),
        content: Text(error),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _mostrarDialogoConfirmacion({
    required String titulo,
    required String mensaje,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(titulo),
        content: Text(mensaje),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              AppLocalizations.of(context).translate('cancel'),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(
              AppLocalizations.of(context).translate('confirm'),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teal = Colors.teal;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context).translate('profile'),
        ),
        backgroundColor: teal,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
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
                                ? const Icon(Icons.person, size: 60, color: Colors.teal)
                                : null,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: _cambiarFoto,
                            child: CircleAvatar(
                              radius: 20,
                              backgroundColor: teal,
                              child: const Icon(Icons.edit, color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _userData?['nombre'] ?? usuario?.displayName ?? usuario?.email ?? 'Usuario',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    usuario?.email ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 40),

                  _tituloSeccion(
                    AppLocalizations.of(context).translate('profile'),
                  ),
                  _itemOpcion(
                    icon: Icons.workspace_premium,
                    color: Colors.orange,
                    titulo: AppLocalizations.of(context).translate('premium_option'),
                    subtitulo: AppLocalizations.of(context).translate('premium_subtitle'),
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
                    titulo: AppLocalizations.of(context).translate('payment_methods'),
                    subtitulo: AppLocalizations.of(context).translate('payment_subtitle'),
                    accion: _irAMetodosPago,
                  ),
                  _itemOpcion(
                    icon: Icons.history,
                    color: Colors.blueGrey,
                    titulo: AppLocalizations.of(context).translate('order_history'),
                    subtitulo: AppLocalizations.of(context).translate('order_history_subtitle'),
                    accion: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PedidosPage()),
                      );
                    },
                  ),
                  _itemOpcion(
                    icon: Icons.language,
                    color: Colors.purple,
                    titulo: AppLocalizations.of(context).translate('language'),
                    subtitulo: AppLocalizations.of(context).translate('language'),
                    accion: _cambiarIdioma,
                  ),
                  _itemOpcion(
                    icon: Icons.help_center,
                    color: Colors.indigo,
                    titulo: AppLocalizations.of(context).translate('help_center'),
                    subtitulo: AppLocalizations.of(context).translate('help_center_subtitle'),
                    accion: _irACentroAyuda,
                  ),
                  _itemOpcion(
                    icon: Icons.lock,
                    color: Colors.redAccent,
                    titulo: AppLocalizations.of(context).translate('privacy_security'),
                    subtitulo: AppLocalizations.of(context).translate('privacy_security_subtitle'),
                    accion: _irAPrivacidad,
                  ),
                  _itemOpcion(
                    icon: Icons.info_outline,
                    color: Colors.teal,
                    titulo: AppLocalizations.of(context).translate('account_info'),
                    subtitulo: AppLocalizations.of(context).translate('account_info_subtitle'),
                    accion: _irAInformacionCuenta,
                  ),
                  const SizedBox(height: 25),
                  ElevatedButton.icon(
                    onPressed: _cerrarSesion,
                    icon: const Icon(Icons.logout),
                    label: Text(
                      AppLocalizations.of(context).translate('logout'),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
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
        title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitulo),
        trailing: const Icon(Icons.chevron_right),
        onTap: accion,
      ),
    );
  }
}