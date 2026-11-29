import 'package:material_ui/material_ui.dart';

import '../state/app_state.dart';
import 'home_shell.dart';

/// 1 · Login — TextFormField · FilledButton · TextButton
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _correo = TextEditingController();
  final _clave = TextEditingController();
  bool _ocultarClave = true;

  @override
  void dispose() {
    _correo.dispose();
    _clave.dispose();
    super.dispose();
  }

  void _ingresar() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    AppScope.read(context).iniciarSesion(_correo.text);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeShell()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Form(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(
                        color: s.primaryContainer,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Icon(Icons.groups_rounded, size: 56, color: s.onPrimaryContainer),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'EPN Clubes',
                    textAlign: TextAlign.center,
                    style: t.textTheme.headlineLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: s.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Encuentra tu club en la Poli',
                    textAlign: TextAlign.center,
                    style: t.textTheme.titleMedium?.copyWith(color: s.onSurfaceVariant),
                  ),
                  const SizedBox(height: 40),
                  TextFormField(
                    controller: _correo,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: (v) {
                      final correo = (v ?? '').trim().toLowerCase();
                      if (correo.isEmpty) return 'Ingresa tu correo';
                      if (!RegExp(r'^[\w.+-]+@epn\.edu\.ec$').hasMatch(correo)) {
                        return 'Usa tu correo @epn.edu.ec';
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Correo institucional',
                      hintText: 'usuario@epn.edu.ec',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _clave,
                    obscureText: _ocultarClave,
                    onFieldSubmitted: (_) => _ingresar(),
                    validator: (v) => (v ?? '').length < 6
                        ? 'La contraseña debe tener al menos 6 caracteres'
                        : null,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        tooltip: _ocultarClave ? 'Mostrar' : 'Ocultar',
                        icon: Icon(_ocultarClave ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                        onPressed: () => setState(() => _ocultarClave = !_ocultarClave),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton(onPressed: _ingresar, child: const Text('Ingresar')),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Recupera tu contraseña desde el portal institucional de la EPN'),
                      ),
                    ),
                    child: const Text('¿Olvidaste tu contraseña?'),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.verified_user_outlined, size: 16, color: s.onSurfaceVariant),
                      const SizedBox(width: 6),
                      Text(
                        'Solo cuentas @epn.edu.ec',
                        style: t.textTheme.bodySmall?.copyWith(color: s.onSurfaceVariant),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
