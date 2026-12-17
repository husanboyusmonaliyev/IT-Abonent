import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

class StatusPill extends StatelessWidget {
  final String label;
  final Color color;
  final Color bgColor;
  final IconData? icon;

  const StatusPill({
    super.key,
    required this.label,
    required this.color,
    required this.bgColor,
    this.icon,
  });

  factory StatusPill.forTicketStatus(String status) {
    switch (status) {
      case 'Yangi':
        return const StatusPill(
          label: 'Yangi',
          color: AppColors.orange,
          bgColor: AppColors.orangeSoft,
          icon: Icons.bolt,
        );
      case 'Jarayonda':
        return const StatusPill(
          label: 'Jarayonda',
          color: AppColors.blue,
          bgColor: AppColors.blueSoft,
          icon: Icons.sync,
        );
      default:
        return const StatusPill(
          label: 'Hal qilindi',
          color: AppColors.success,
          bgColor: AppColors.successSoft,
          icon: Icons.check_circle_outline,
        );
    }
  }

  factory StatusPill.forDeviceStatus(String status) {
    switch (status) {
      case 'Soz':
        return const StatusPill(
          label: 'Soz',
          color: AppColors.success,
          bgColor: AppColors.successSoft,
          icon: Icons.verified_outlined,
        );
      case 'Profilaktika kerak':
        return const StatusPill(
          label: 'Profilaktika kerak',
          color: AppColors.warning,
          bgColor: AppColors.warningSoft,
          icon: Icons.build_circle_outlined,
        );
      default:
        return const StatusPill(
          label: 'Ta’mirda',
          color: AppColors.danger,
          bgColor: AppColors.dangerSoft,
          icon: Icons.warning_amber_rounded,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class SlaTimerBadge extends StatefulWidget {
  final SupportTicket ticket;

  const SlaTimerBadge({super.key, required this.ticket});

  @override
  State<SlaTimerBadge> createState() => _SlaTimerBadgeState();
}

class _SlaTimerBadgeState extends State<SlaTimerBadge> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.ticket.status != 'Hal qilindi') {
      _timer = Timer.periodic(const Duration(seconds: 15), (_) {
        if (mounted) setState(() {});
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.ticket.status == 'Hal qilindi') {
      return const StatusPill(
        label: 'SLA bajarildi',
        color: AppColors.success,
        bgColor: AppColors.successSoft,
        icon: Icons.timer_outlined,
      );
    }

    final remaining = widget.ticket.slaRemaining;
    final mins = remaining.inMinutes;
    final secs = remaining.inSeconds % 60;
    final expired = remaining == Duration.zero;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: expired ? AppColors.dangerSoft : AppColors.navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.timer_outlined,
            size: 14,
            color: expired ? AppColors.danger : Colors.white,
          ),
          const SizedBox(width: 4),
          Text(
            expired
                ? 'SLA muddati o‘tdi'
                : 'SLA: ${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}',
            style: TextStyle(
              color: expired ? AppColors.danger : Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maxfiylik siyosati')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _PolicySection(
            title: '1. Umumiy qoidalar',
            body:
                'IT-Abonent mobil ilovasi kichik tashkilotlar (o‘quv markazlari, klinikalar, dorixonalar va ofislar) uchun texnik xizmat arizalarini yuritish, qurilmalar hisobini saqlash va rejali profilaktika jadvalini kuzatish uchun mo‘ljallangan.',
          ),
          _PolicySection(
            title: '2. Ma’lumotlarni saqlash',
            body:
                'Ilovadagi barcha tashkilot ma’lumotlari, texnika ro‘yxati, texnik arizalar va profilaktika hisobotlari foydalanuvchining o‘z qurilmasidagi mahalliy SQLite ma’lumotlar bazasida saqlanadi. Ilova uchinchi tomon reklama yoki kuzatuv (tracking) SDK laridan foydalanmaydi.',
          ),
          _PolicySection(
            title: '3. Telegram-bot integratsiyasi (ixtiyoriy)',
            body:
                'Foydalanuvchi o‘z xohishiga ko‘ra Sozlamalar bo‘limida shaxsiy Telegram Bot Token va Chat ID ma’lumotlarini kiritgan taqdirdagina, yangi ariza matni Telegram Bot API (api.telegram.org) orqali ko‘rsatilgan chatga yuboriladi. Token va Chat ID faqat qurilma xotirasida saqlanadi.',
          ),
          _PolicySection(
            title: '4. Ruxsatlar va xavfsizlik',
            body:
                'Ilova faqat ixtiyoriy Telegram-bot xabarnomalari va tashqi havolalarni ochish uchun INTERNET ruxsatidan foydalanadi. Kamera, mikrofon, kontaktlar yoki joylashuv ma’lumotlari yig‘ilmaydi.',
          ),
          _PolicySection(
            title: '5. Bog‘lanish',
            body:
                'Maxfiylik siyosati bo‘yicha savollar uchun: support@it-abonent.uz | +998 90 123 45 67.',
          ),
        ],
      ),
    );
  }
}

class _PolicySection extends StatelessWidget {
  final String title;
  final String body;

  const _PolicySection({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
