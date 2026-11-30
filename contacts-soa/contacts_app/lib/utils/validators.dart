String? validateEmail(String? value) {
  final s = (value ?? '').trim();
  if (s.isEmpty) return 'L\'email est obligatoire';
  if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) return 'Email invalide';
  return null;
}

String? validatePassword(String? value) {
  final s = value ?? '';
  if (s.isEmpty) return 'Le mot de passe est obligatoire';
  if (s.length < 6) return 'Au moins 6 caractères';
  return null;
}
