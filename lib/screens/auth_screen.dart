import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:happybee/core/theme/brand_colors.dart';
import 'package:happybee/data/auth_repository.dart';
import 'package:happybee/providers.dart';
import 'package:happybee/widgets/common.dart';

/// Registro e inicio de sesión (RF-01 / RF-02, SPEC-001).
class AuthScreen extends ConsumerStatefulWidget {
  const AuthScreen({super.key, this.startInRegister = false});
  final bool startInRegister;

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  late bool _register = widget.startInRegister;
  bool _busy = false;
  bool _hidePass = true;
  String? _error;

  static final _emailRe = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(authRepositoryProvider);
    try {
      if (_register) {
        await repo.register(
          nombre: _nameCtrl.text,
          email: _emailCtrl.text,
          password: _passCtrl.text,
        );
      } else {
        await repo.signIn(email: _emailCtrl.text, password: _passCtrl.text);
      }
      // Éxito: AuthGate detecta la sesión y muestra el panel.
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Ocurrió un error inesperado. Inténtalo otra vez.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_register ? 'Crear cuenta' : 'Iniciar sesión')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Image.asset('assets/brand/logo/isotipo.png', height: 110),
                ),
                const SizedBox(height: 8),
                Center(
                  child: Text(
                    _register ? '¡Bienvenido/a a HappyBee!' : '¡Qué bueno verte de nuevo!',
                    style: theme.textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
                if (_register) ...[
                  TextFormField(
                    controller: _nameCtrl,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    maxLength: 40,
                    decoration: const InputDecoration(
                      labelText: 'Tu nombre',
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (v) {
                      final t = (v ?? '').trim();
                      if (t.length < 2) return 'Ingresa tu nombre (mínimo 2 letras).';
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                ],
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico',
                    prefixIcon: Icon(Icons.email),
                  ),
                  validator: (v) {
                    final t = (v ?? '').trim();
                    if (!_emailRe.hasMatch(t)) return 'Ingresa un correo válido.';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _passCtrl,
                  obscureText: _hidePass,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _busy ? null : _submit(),
                  decoration: InputDecoration(
                    labelText: 'Contraseña',
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      tooltip: _hidePass ? 'Mostrar' : 'Ocultar',
                      icon: Icon(_hidePass ? Icons.visibility : Icons.visibility_off),
                      onPressed: () => setState(() => _hidePass = !_hidePass),
                    ),
                  ),
                  validator: (v) {
                    if ((v ?? '').length < 6) return 'Mínimo 6 caracteres.';
                    return null;
                  },
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: BrandColors.error.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: BrandColors.error),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: BrandColors.error),
                        const SizedBox(width: 8),
                        Expanded(child: Text(_error!)),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                WideButton(
                  label: _register ? 'Crear cuenta' : 'Entrar',
                  busy: _busy,
                  onPressed: _submit,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => setState(() {
                            _register = !_register;
                            _error = null;
                          }),
                  child: Text(_register
                      ? '¿Ya tienes cuenta? Inicia sesión'
                      : '¿Eres nuevo/a? Crea tu cuenta'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
