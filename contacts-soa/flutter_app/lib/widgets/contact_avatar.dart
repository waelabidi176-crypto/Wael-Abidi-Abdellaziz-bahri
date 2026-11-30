import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/contact.dart';

/// Avatar : photo du contact (Base64) ou ses initiales.
class ContactAvatar extends StatelessWidget {
  final Contact contact;
  final double radius;

  const ContactAvatar({super.key, required this.contact, this.radius = 24});

  @override
  Widget build(BuildContext context) {
    ImageProvider? image;
    final photo = contact.photo;
    if (photo != null && photo.isNotEmpty) {
      try {
        image = MemoryImage(base64Decode(photo));
      } catch (_) {
        image = null;
      }
    }
    return CircleAvatar(
      radius: radius,
      backgroundImage: image,
      child: image == null
          ? Text(contact.initials, style: TextStyle(fontSize: radius * 0.7, fontWeight: FontWeight.bold))
          : null,
    );
  }
}
