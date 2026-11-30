import 'dart:async';

import 'package:flutter/material.dart';

import '../models/contact.dart';
import '../services/api_exception.dart';
import '../services/auth_service.dart';
import '../services/contact_service.dart';
import '../widgets/contact_avatar.dart';
import 'contact_details_page.dart';
import 'contact_form_page.dart';
import 'login_page.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key});

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  List<Contact> _contacts = [];
  bool _loading = true;
  bool _searching = false;
  bool _asc = true;
  String? _error;
  final _searchCtrl = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _goToLogin({String? info}) {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => LoginPage(info: info)),
      (route) => false,
    );
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await ContactService.list(
        nom: _searchCtrl.text.trim(),
        tri: _asc ? 'asc' : 'desc',
      );
      if (!mounted) return;
      setState(() => _contacts = data);
    } on UnauthorizedException {
      if (mounted) _goToLogin(info: 'Session expirée, veuillez vous reconnecter');
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onSearchChanged(String _) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _load);
  }

  Future<void> _logout() async {
    await AuthService.logout();
    if (mounted) _goToLogin();
  }

  Future<void> _openForm() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const ContactFormPage()),
    );
    if (saved == true) _load();
  }

  Future<void> _openDetails(Contact contact) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ContactDetailsPage(contact: contact)),
    );
    if (mounted) _load();
  }

  Widget _body() {
    if (_loading && _contacts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 64, color: Colors.grey),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(onPressed: _load, child: const Text('Réessayer')),
            ],
          ),
        ),
      );
    }
    if (_contacts.isEmpty) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.contacts_outlined, size: 96, color: Colors.grey),
            SizedBox(height: 12),
            Text('Aucun contact', style: TextStyle(fontSize: 20, color: Colors.grey)),
            SizedBox(height: 4),
            Text('Appuyez sur + pour en ajouter un', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      child: ListView.builder(
        itemCount: _contacts.length,
        itemBuilder: (context, index) {
          final contact = _contacts[index];
          return ListTile(
            leading: ContactAvatar(contact: contact),
            title: Text(contact.fullName),
            subtitle: Text(contact.telephone),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openDetails(contact),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _searching
            ? TextField(
                controller: _searchCtrl,
                autofocus: true,
                decoration: const InputDecoration(hintText: 'Rechercher par nom...', border: InputBorder.none),
                onChanged: _onSearchChanged,
              )
            : Text('Contacts (${_contacts.length})'),
        actions: [
          IconButton(
            icon: Icon(_searching ? Icons.close : Icons.search),
            tooltip: 'Rechercher',
            onPressed: () {
              setState(() {
                _searching = !_searching;
              });
              if (!_searching && _searchCtrl.text.isNotEmpty) {
                _searchCtrl.clear();
                _load();
              }
            },
          ),
          IconButton(
            icon: Icon(_asc ? Icons.arrow_downward : Icons.arrow_upward),
            tooltip: _asc ? 'Tri : A → Z' : 'Tri : Z → A',
            onPressed: () {
              setState(() => _asc = !_asc);
              _load();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Déconnexion',
            onPressed: _logout,
          ),
        ],
      ),
      body: _body(),
      floatingActionButton: FloatingActionButton(
        heroTag: 'add',
        tooltip: 'Ajouter un contact',
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}
