import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/contact.dart';
import '../services/api_exception.dart';
import '../services/contact_service.dart';
import '../services/soap_service.dart';
import '../utils/validators.dart';
import 'login_page.dart';

/// Ajout / modification d'un contact.
/// Avant l'enregistrement, le numero et l'email sont verifies par le service SOAP ValidationContact.
class ContactFormPage extends StatefulWidget {
  final Contact? contact;
  const ContactFormPage({super.key, this.contact});

  @override
  State<ContactFormPage> createState() => _ContactFormPageState();
}

class _ContactFormPageState extends State<ContactFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nom;
  late final TextEditingController _prenom;
  late final TextEditingController _telephone;
  late final TextEditingController _email;
  String? _photo;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final c = widget.contact;
    _nom = TextEditingController(text: c?.nom ?? '');
    _prenom = TextEditingController(text: c?.prenom ?? '');
    _telephone = TextEditingController(text: c?.telephone ?? '');
    _email = TextEditingController(text: c?.email ?? '');
    _photo = c?.photo;
  }

  @override
  void dispose() {
    _nom.dispose();
    _prenom.dispose();
    _telephone.dispose();
    _email.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 60,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _photo = base64Encode(bytes));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible de charger l\'image')),
        );
      }
    }
  }

  void _showSourceSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Galerie'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Caméra'),
              onTap: () {
                Navigator.pop(ctx);
                _pickImage(ImageSource.camera);
              },
            ),
            if (_photo != null)
              ListTile(
                leading: const Icon(Icons.delete),
                title: const Text('Supprimer la photo'),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _photo = null);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      // 1) Validation par le service SOAP
      final telephone = _telephone.text.trim();
      if (!await SoapService.validerNumero(telephone)) {
        if (mounted) setState(() => _error = 'Numéro de téléphone invalide (refusé par le service SOAP)');
        return;
      }
      final email = _email.text.trim();
      if (email.isNotEmpty && !await SoapService.validerEmail(email)) {
        if (mounted) setState(() => _error = 'Adresse email invalide (refusée par le service SOAP)');
        return;
      }

      // 2) Enregistrement via l'API REST
      final contact = Contact(
        id: widget.contact?.id,
        nom: _nom.text.trim(),
        prenom: _prenom.text.trim(),
        telephone: telephone,
        email: email.isEmpty ? null : email,
        photo: _photo,
      );
      if (widget.contact == null) {
        await ContactService.create(contact);
      } else {
        await ContactService.update(contact);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on UnauthorizedException {
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage(info: 'Session expirée, veuillez vous reconnecter')),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;
    if (_photo != null && _photo!.isNotEmpty) {
      try {
        image = MemoryImage(base64Decode(_photo!));
      } catch (_) {
        image = null;
      }
    }
    final editing = widget.contact != null;
    return Scaffold(
      appBar: AppBar(title: Text(editing ? 'Modifier le contact' : 'Nouveau contact')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              GestureDetector(
                onTap: _showSourceSheet,
                child: CircleAvatar(
                  radius: 56,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: image,
                  child: image == null ? Icon(Icons.add_a_photo, size: 36, color: Colors.grey[700]) : null,
                ),
              ),
              const SizedBox(height: 8),
              const Text('Appuyez pour ajouter une photo', style: TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nom,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Veuillez entrer un nom' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _prenom,
                decoration: const InputDecoration(
                  labelText: 'Prénom',
                  prefixIcon: Icon(Icons.person_outline),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Veuillez entrer un prénom' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _telephone,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Téléphone',
                  prefixIcon: Icon(Icons.phone),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  final s = (v ?? '').trim();
                  if (s.isEmpty) return 'Veuillez entrer un numéro';
                  if (!RegExp(r'^[+0-9 .\-]{8,20}$').hasMatch(s)) return 'Format de numéro invalide';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email (optionnel)',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? null : validateEmail(v),
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(editing ? 'Modifier' : 'Ajouter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
