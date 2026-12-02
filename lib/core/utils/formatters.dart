import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class AppFormatters {
  static final _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String rupiah(num? amount) {
    if (amount == null || !amount.isFinite) return 'Rp 0';
    try {
      return _rupiahFormatter.format(amount);
    } catch (_) {
      return 'Rp ${amount.toInt()}';
    }
  }

  static String roleLabel(String? role) {
    return switch (role) {
      'administrator' => 'Administrator',
      'pegawai' => 'Pegawai / Kasir',
      'teknisi' => 'Teknisi',
      _ => role ?? 'Pengguna',
    };
  }

  static String serviceStatusLabel(String status) {
    return switch (status) {
      'waiting_checking' => 'Menunggu Dicek',
      'waiting_approval' => 'Menunggu Konfirmasi',
      'approved' => 'Disetujui',
      'in_progress' => 'Sedang Diperbaiki',
      'completed' => 'Selesai',
      'taken' => 'Sudah Diambil',
      'cancelled' => 'Dibatalkan',
      'returned' => 'Dikembalikan',
      _ => status,
    };
  }

  static Color serviceStatusColor(String status) {
    return switch (status) {
      'waiting_checking' => const Color(0xFFEC4899),
      'waiting_approval' => const Color(0xFFF97316),
      'approved' => const Color(0xFF14B8A6),
      'in_progress' => const Color(0xFF2563EB),
      'completed' => const Color(0xFF10B981),
      'taken' => const Color(0xFF059669),
      'cancelled' => const Color(0xFFEF4444),
      'returned' => const Color(0xFF64748B),
      _ => const Color(0xFF64748B),
    };
  }
}

