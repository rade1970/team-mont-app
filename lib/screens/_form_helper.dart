
import 'package:flutter/material.dart';

InputDecoration fieldDec(String label) => InputDecoration(
  labelText: label,
  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
);

String? requiredVal(String? v) => (v == null || v.trim().isEmpty) ? 'Obavezno polje' : null;
