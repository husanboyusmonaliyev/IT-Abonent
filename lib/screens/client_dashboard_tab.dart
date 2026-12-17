import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class ClientDashboardTab extends StatelessWidget {
  final Organization organization;
  final List<DeviceItem> devices;
  final List<SupportTicket> tickets;
  final List<PreventiveVisit> visits;
  final VoidCallback onCreateTicket;
  final VoidCallback onRequestFreeAudit;
  final VoidCallback onOpenCalculator;
  final VoidCallback onOpenVisits;

  const ClientDashboardTab({
    super.key,
    required this.organization,
    required this.devices,
    required this.tickets,
    required this.visits,
    required this.onCreateTicket,
    required this.onRequestFreeAudit,
    required this.onOpenCalculator,
    required this.onOpenVisits,
  });

  @override
  Widget build(BuildContext context) {
    final plan = organization.plan;
    final activeTickets =
        tickets.where((t) => t.status != 'Hal qilindi').toList();
    final nextVisit = visits
        .where((v) => v.status == 'Rejalashtirilgan')
        .toList()
      ..sort((a, b) => a.scheduledDate.compareTo(b.scheduledDate));
    final devicesNeedingCare =
        devices.where((d) => d.status != 'Soz').length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Hero card with active subscription & SLA promise
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.navy, AppColors.navyLight],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.blue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'TARIF: ${plan.name.toUpperCase()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.orange.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppColors.orange),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bolt, size: 14, color: AppColors.orange),
                        SizedBox(width: 4),
                        Text(
                          '15 daq SLA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                organization.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${organization.segment} • ${organization.computerCount} ta kompyuter',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.78),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _HeroMetric(
                    label: 'Oylik to‘lov',
                    value: AppFormatters.som(plan.monthlyPriceSom),
                  ),
                  const SizedBox(width: 12),
                  _HeroMetric(
                    label: 'Joyiga chiqish',
                    value: 'Oyiga ${plan.visitsPerMonth} marta',
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Quick action buttons
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: onCreateTicket,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.support_agent),
                label: const Text('Tezkor ariza'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: onRequestFreeAudit,
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.fact_check_outlined, color: AppColors.blue),
                label: const Text('Bepul audit'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Active ticket SLA banner if present
        if (activeTickets.isNotEmpty) ...[
          Card(
            color: AppColors.orangeSoft,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.notifications_active,
                          color: AppColors.orange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Faol ariza: ${activeTickets.first.category}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                      SlaTimerBadge(ticket: activeTickets.first),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    activeTickets.first.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],

        // 3 KPI summary cards
        Row(
          children: [
            Expanded(
              child: _StatTile(
                icon: Icons.devices_outlined,
                iconColor: AppColors.blue,
                title: 'Texnikalar',
                value: '${devices.length} ta',
                subtitle: devicesNeedingCare > 0
                    ? '$devicesNeedingCare ta e’tibor talab'
                    : 'Barchasi soz',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: onOpenVisits,
                borderRadius: BorderRadius.circular(16),
                child: _StatTile(
                  icon: Icons.event_available,
                  iconColor: AppColors.success,
                  title: 'Keyingi ko‘rik',
                  value: nextVisit.isNotEmpty
                      ? AppFormatters.dateShort(nextVisit.first.scheduledDate)
                      : 'Rejada yo‘q',
                  subtitle: 'Har 15 kunda profilaktika',
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // 4-step service lifecycle from Slide 7
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Xizmat ko‘rsatish bosqichlari',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 12),
                _StageRow(
                  step: 1,
                  title: 'Bepul audit',
                  desc: 'Texnika va tarmoq holatini joyida baholash',
                  currentStage: organization.auditStage,
                ),
                _StageRow(
                  step: 2,
                  title: 'Shartnoma va sozlash',
                  desc: 'Masofaviy kirish va antivirus o‘rnatish',
                  currentStage: organization.auditStage,
                ),
                _StageRow(
                  step: 3,
                  title: 'Doimiy nazorat',
                  desc: 'Ilova va Telegram-bot orqali tezkor ariza qabuli',
                  currentStage: organization.auditStage,
                ),
                _StageRow(
                  step: 4,
                  title: 'Rejali profilaktika',
                  desc: 'Har 15 kunda joyida texnik ko‘rik',
                  currentStage: organization.auditStage,
                  isLast: true,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Savings banner CTA
        InkWell(
          onTap: onOpenCalculator,
          borderRadius: BorderRadius.circular(16),
          child: Card(
            color: AppColors.blueSoft,
            child: const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.blue,
                    foregroundColor: Colors.white,
                    child: Icon(Icons.calculate_outlined),
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Oyiga 6,5 mln so‘mgacha tejamkorlik',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: AppColors.navy,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Shtatdagi xodim bilan solishtiruvchi kalkulyatorni oching',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right, color: AppColors.blue),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String label;
  final String value;

  const _HeroMetric({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String value;
  final String subtitle;

  const _StatTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.value,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: iconColor, size: 18),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  final int step;
  final String title;
  final String desc;
  final int currentStage;
  final bool isLast;

  const _StageRow({
    required this.step,
    required this.title,
    required this.desc,
    required this.currentStage,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final completed = step <= currentStage;
    return Padding(
      padding: EdgeInsets.only(bottom: isLast ? 0 : 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: completed ? AppColors.blue : AppColors.border,
              shape: BoxShape.circle,
            ),
            child: completed
                ? const Icon(Icons.check, size: 15, color: Colors.white)
                : Text(
                    '$step',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textSecondary,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: completed ? AppColors.navy : AppColors.textSecondary,
                  ),
                ),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
