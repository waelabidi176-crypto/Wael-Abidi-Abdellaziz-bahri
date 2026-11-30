import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/contact.dart';
import '../services/api_exception.dart';
import '../services/contact_service.dart';
import '../services/launcher.dart';
import '../widgets/contact_avatar.dart';
import 'contact_form_page.dart';
import 'login_page.dart';

class ContactDetailsPage extends StatefulWidget {
  final Contact contact;
  const ContactDetailsPage({super.key, required this.contact});

  @override
  State<ContactDetailsPage> createState() => _ContactDetailsPageState();
}

class _ContactDetailsPageState extends State<ContactDetailsPage> {
  late Contact _contact;

  @override
  void initState() {
    super.initState();
    _contact = widget.contact;
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _launch(Future<bool> Function() action) async {
    final ok = await action();
    if (!ok && mounted) _snack('Impossible d\'ouvrir l\'application correspondante');
  }

  void _copy(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    _snack('$label copié dans le presse-papier');
  }

  Future<void> _edit() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ContactFormPage(contact: _contact)),
    );
    if (saved != true) return;
    try {
      final updated = await ContactService.get(_contact.id!);
      if (mounted) setState(() => _contact = updated);
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    }
  }

  Future<void> _delete() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Voulez-vous vraiment supprimer ce contact ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ContactService.delete(_contact.id!);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on UnauthorizedException {
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage(info: 'Session expirée, veuillez vous reconnecter')),
        (route) => false,
      );
    } on ApiException catch (e) {
      if (mounted) _snack(e.message);
    }
  }

  Widget _action(IconData icon, String label, Color color, VoidCallback onTap) {
    return Column(
      children: [
        FloatingActionButton(
          heroTag: 'action_$label',
          backgroundColor: color,
          foregroundColor: Colors.white,
          onPressed: onTap,
          child: Icon(icon),
        ),
        const SizedBox(height: 8),
        Text(label),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final String email = _contact.email ?? '';
    final bool hasEmail = email.isNotEmpty;
    return Scaffold(
      appBar: AppBar(
        title: Text(_contact.fullName),
        actions: [
          IconButton(icon: const Icon(Icons.edit), tooltip: 'Modifier', onPressed: _edit),
          IconButton(icon: const Icon(Icons.delete), tooltip: 'Supprimer', onPressed: _delete),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 200,
              width: double.infinity,
              color: Colors.indigo[50],
              child: Center(child: ContactAvatar(contact: _contact, radius: 60)),
            ),
            const SizedBox(height: 20),
            Text(_contact.fullName, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _action(Icons.call, 'Appeler', Colors.green,
                    () => _launch(() => LauncherService.call(_contact.telephone))),
                _action(Icons.message, 'Message', Colors.blue,
                    () => _launch(() => LauncherService.sms(_contact.telephone))),
                if (hasEmail)
                  _action(Icons.email, 'Email', Colors.orange,
                      () => _launch(() => LauncherService.email(email))),
              ],
            ),
            const SizedBox(height: 24),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.phone, color: Colors.blue),
              title: const Text('Téléphone'),
              subtitle: Text(_contact.telephone),
              trailing: IconButton(
                icon: const Icon(Icons.copy, size: 20),
                onPressed: () => _copy(_contact.telephone, 'Téléphone'),
              ),
            ),
            if (hasEmail) ...[
              const Divider(),
              ListTile(
                leading: const Icon(Icons.email, color: Colors.blue),
                title: const Text('Email'),
                subtitle: Text(email),
                trailing: IconButton(
                  icon: const Icon(Icons.copy, size: 20),
                  onPressed: () => _copy(email, 'Email'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
