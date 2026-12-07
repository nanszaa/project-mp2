import 'package:flutter/material.dart';

/// Warna & label status pesanan. Urutan cek penting: "unpaid"/"belum"
/// mengandung kata "paid", jadi dicek lebih dulu agar tidak jadi hijau.
Color orderStatusColor(String status) {
  final s = status.toLowerCase();
  if (s.contains('batal') || s.contains('cancel')) return Colors.redAccent;
  if (s.contains('belum') || s.contains('unpaid')) return Colors.orange.shade800;
  if (s.contains('selesai') ||
      s.contains('done') ||
      s.contains('complete') ||
      s.contains('paid')) {
    return Colors.green;
  }
  return Colors.orange.shade800; // Pending / Diproses
}

String orderStatusLabel(String status) =>
    status.trim().isEmpty ? 'Diproses' : status.trim();