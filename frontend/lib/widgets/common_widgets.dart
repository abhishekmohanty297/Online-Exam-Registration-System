import 'package:flutter/material.dart';

// ─────────────────────────────────────────────
// App Theme
// ─────────────────────────────────────────────
class AppTheme {
  // Brand Colors matching your dark dashboard
  static const Color background = Color(0xFF0F172A); // Deep Navy
  static const Color cardColor = Color(0xFF1E293B);  // Lighter Navy-Grey
  static const Color primary = Color(0xFF3B82F6);    // Modern Blue
  static const Color success = Color(0xFF14B8A6);    // Teal
  static const Color warning = Color(0xFFF59E0B);    // Amber
  static const Color danger = Color(0xFFEF4444);     // Red
  static const Color textMain = Colors.white;        // White
  static const Color textSub = Color(0xFF94A3B8);    // Muted Blue-Grey

  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark, // Enables dark mode defaults
        scaffoldBackgroundColor: background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          brightness: Brightness.dark,
          surface: cardColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: cardColor,
          foregroundColor: textMain,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: textMain,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: background,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          labelStyle: const TextStyle(color: textSub),
        ),
        cardTheme: CardTheme(
          color: cardColor,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        ),
      );
}

// ─────────────────────────────────────────────
// Loading Button
// ─────────────────────────────────────────────
class LoadingButton extends StatelessWidget {
  final bool loading;
  final VoidCallback? onPressed;
  final String label;
  final IconData? icon;

  const LoadingButton({
    super.key,
    required this.loading,
    required this.onPressed,
    required this.label,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      child: loading
          ? const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
                Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
    );
  }
}

// ─────────────────────────────────────────────
// Status Badge
// ─────────────────────────────────────────────
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge(this.status, {super.key});

  Color get _color {
    switch (status.toLowerCase()) {
      case 'approved':  return AppTheme.success;
      case 'rejected':  return AppTheme.danger;
      case 'pending':   return AppTheme.warning;
      default:          return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: _color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: _color.withOpacity(0.5)),
        ),
        child: Text(
          status.toUpperCase(),
          style: TextStyle(color: _color, fontWeight: FontWeight.bold, fontSize: 11),
        ),
      );
}

// ─────────────────────────────────────────────
// Info Row (label + value)
// ─────────────────────────────────────────────
class InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const InfoRow({super.key, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 16, color: AppTheme.primary),
            const SizedBox(width: 8),
            Text('$label: ', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.textMain)),
            Expanded(child: Text(value, style: const TextStyle(fontSize: 13, color: AppTheme.textSub))),
          ],
        ),
      );
}

// ─────────────────────────────────────────────
// Empty State
// ─────────────────────────────────────────────
class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 72, color: AppTheme.textSub.withOpacity(0.5)),
              const SizedBox(height: 16),
              Text(title,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
              const SizedBox(height: 8),
              Text(subtitle,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppTheme.textSub, fontSize: 14)),
            ],
          ),
        ),
      );
}

// ─────────────────────────────────────────────
// Error Snackbar helper
// ─────────────────────────────────────────────
void showSnack(BuildContext context, String msg, {bool error = false}) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    content: Text(msg, style: const TextStyle(color: Colors.white)),
    backgroundColor: error ? AppTheme.danger : AppTheme.success,
    behavior: SnackBarBehavior.floating,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
  ));
}