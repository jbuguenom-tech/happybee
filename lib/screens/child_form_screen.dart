import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:happybee/core/config.dart';
import 'package:happybee/core/theme/brand_colors.dart';
import 'package:happybee/models/child.dart';
import 'package:happybee/providers.dart';
import 'package:happybee/widgets/common.dart';

/// Crear / editar perfil infantil (RF-03, SPEC-002).
class ChildFormScreen extends ConsumerStatefulWidget {
  const ChildFormScreen({super.key, this.child});

  /// null = crear; distinto de null = editar.
  final Child? child;

  @override
  ConsumerState<ChildFormScreen> createState() => _ChildFormScreenState();
}

class _ChildFormScreenState extends ConsumerState<ChildFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl =
      TextEditingController(text: widget.child?.nombre ?? '');
  late int _age = widget.child?.edad ?? AppConfig.minChildAge;
  late String _avatar = widget.child?.avatar ?? Avatars.all.keys.first;
  bool _busy = false;
  String? _error;

  bool get _editing => widget.child != null;

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final uid = ref.read(currentUidProvider);
    if (uid == null) {
      setState(() => _error = 'Tu sesión expiró. Vuelve a iniciar sesión.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final repo = ref.read(childRepositoryProvider);
    try {
      if (_editing) {
        await repo.update(
          childId: widget.child!.id,
          nombre: _nameCtrl.text,
          edad: _age,
          avatar: _avatar,
        );
      } else {
        final id = await repo.create(
          uid: uid,
          nombre: _nameCtrl.text,
          edad: _age,
          avatar: _avatar,
        );
        ref.read(selectedChildIdProvider.notifier).select(id);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_editing ? 'Perfil actualizado ✅' : 'Perfil creado ✅')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() => _error = 'No se pudo guardar el perfil. Revisa tu conexión.\n$e');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_editing ? 'Editar perfil' : 'Nuevo perfil')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: CircleAvatar(
                    radius: 48,
                    backgroundColor: BrandColors.sky,
                    child: Text(Avatars.emoji(_avatar),
                        style: const TextStyle(fontSize: 48)),
                  ),
                ),
                const SizedBox(height: 24),
                Text('Elige un avatar', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    for (final entry in Avatars.all.entries)
                      Semantics(
                        label: 'Avatar ${entry.key}',
                        selected: entry.key == _avatar,
                        child: GestureDetector(
                          onTap: () => setState(() => _avatar = entry.key),
                          child: Container(
                            width: 56,
                            height: 56,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: entry.key == _avatar
                                    ? BrandColors.blue
                                    : BrandColors.sky,
                                width: entry.key == _avatar ? 4 : 2,
                              ),
                            ),
                            child: Text(entry.value,
                                style: const TextStyle(fontSize: 28)),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 40,
                  decoration: const InputDecoration(
                    labelText: 'Nombre (puede ser un apodo)',
                    prefixIcon: Icon(Icons.face),
                    helperText: 'Usa datos ficticios en demostraciones.',
                  ),
                  validator: (v) {
                    if ((v ?? '').trim().isEmpty) return 'Ingresa un nombre.';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                Text('Edad', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (var a = AppConfig.minChildAge; a <= AppConfig.maxChildAge; a++)
                      ChoiceChip(
                        label: Text('$a'),
                        selected: _age == a,
                        selectedColor: BrandColors.yellow,
                        onSelected: (_) => setState(() => _age = a),
                      ),
                  ],
                ),
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Text(_error!, style: const TextStyle(color: BrandColors.error)),
                ],
                const SizedBox(height: 24),
                WideButton(
                  label: _editing ? 'Guardar cambios' : 'Crear perfil',
                  busy: _busy,
                  onPressed: _save,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
