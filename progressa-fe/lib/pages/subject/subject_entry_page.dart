import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:progressa/data/providers/auth_provider.dart';
import 'package:progressa/core/utils/toast_utils.dart';
import 'package:progressa/core/widgets/base/base_text_field.dart';
import 'package:progressa/core/widgets/base/base_button.dart';
import 'package:progressa/data/providers/academic_provider.dart';

class SubjectEntryPage extends ConsumerStatefulWidget {
  final Map<String, dynamic>? subject;

  const SubjectEntryPage({super.key, this.subject});

  @override
  ConsumerState<SubjectEntryPage> createState() => _SubjectEntryPageState();
}

class _SubjectEntryPageState extends ConsumerState<SubjectEntryPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _codeController;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    String nameText = '';

    if (widget.subject != null) {
      final name = widget.subject!['name'];
      if (name is Map) {
        nameText = (name['fr'] ?? name['en'] ?? '').toString();
      } else {
        nameText = name?.toString() ?? '';
      }
    }

    _nameController = TextEditingController(text: nameText);
    _codeController = TextEditingController(
      text: widget.subject?['code']?.toString() ?? '',
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => isSaving = true);
    try {
      final apiClient = ref.read(apiClientProvider);
      final data = {
        'name': _nameController.text.trim(),
        'code': _codeController.text.trim(),
      };

      final response = widget.subject == null
          ? await apiClient.dio.post('/subjects', data: data)
          : await apiClient.dio.put(
              '/subjects/${widget.subject!['id']}',
              data: data,
            );

      if (response.statusCode == 201 || response.statusCode == 200) {
        ref.invalidate(subjectsProvider);
        if (mounted) {
          ToastUtils.showSuccess(
            widget.subject == null
                ? 'Matière créée avec succès'
                : 'Matière mise à jour avec succès',
          );
          Navigator.pop(context);
        }
      }
    } catch (_) {
      // Error is handled by ApiClient interceptor
    } finally {
      if (mounted) setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.subject == null ? 'Nouvelle matière' : 'Modifier la matière',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              BaseTextField(
                controller: _nameController,
                label: 'Nom de la matière',
                validator: (val) {
                  if (_nameController.text.isEmpty) {
                    return 'Le champ Nom de la matière est requis';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              BaseTextField(
                controller: _codeController,
                label: 'Code de la matière',
              ),
              const SizedBox(height: 40),
              BaseButton(
                text: 'Enregistrer la matière',
                onPressed: _save,
                isLoading: isSaving,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
