import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class AdminQueueTab extends StatelessWidget {
  final List<SupportTicket> allTickets;
  final Future<void> Function(int ticketId) onAcceptTicket;
  final Future<void> Function(int ticketId, String note) onResolveTicket;

  const AdminQueueTab({
    super.key,
    required this.allTickets,
    required this.onAcceptTicket,
    required this.onResolveTicket,
  });

  @override
  Widget build(BuildContext context) {
    final openCount =
        allTickets.where((t) => t.status != 'Hal qilindi').length;
    final newCount = allTickets.where((t) => t.status == 'Yangi').length;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              const Icon(Icons.engineering, color: AppColors.orange, size: 32),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Usta / Dispetcher navbati',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Faol arizalar: $openCount ta ($newCount ta yangi SLA kutilmoqda)',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ...allTickets.map((ticket) {
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      StatusPill.forTicketStatus(ticket.status),
                      const SizedBox(width: 8),
                      SlaTimerBadge(ticket: ticket),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    ticket.orgName,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.blue,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ticket.category,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '💻 ${ticket.deviceName} • ${ticket.urgency}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(ticket.description),
                  if (ticket.technicianNote.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Izoh: ${ticket.technicianNote}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  if (ticket.status != 'Hal qilindi') ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (ticket.status == 'Yangi')
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: ticket.id == null
                                  ? null
                                  : () => onAcceptTicket(ticket.id!),
                              icon: const Icon(Icons.play_arrow),
                              label: const Text('Qabul qilish'),
                            ),
                          ),
                        if (ticket.status == 'Yangi') const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: ticket.id == null
                                ? null
                                : () => _showResolveDialog(context, ticket),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.success,
                            ),
                            icon: const Icon(Icons.check),
                            label: const Text('Hal qilindi'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _showResolveDialog(
    BuildContext context,
    SupportTicket ticket,
  ) async {
    final noteCtrl = TextEditingController(
      text: 'Masofadan ulanib muammo bartaraf etildi.',
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Arizani yopish'),
        content: TextField(
          controller: noteCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Bajarilgan ish hisoboti',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () async {
              final text = noteCtrl.text.trim();
              if (text.isEmpty || ticket.id == null) return;
              await onResolveTicket(ticket.id!, text);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Tasdiqlash'),
          ),
        ],
      ),
    );
  }
}

class AdminClientsVisitsTab extends StatelessWidget {
  final List<Organization> organizations;
  final List<PreventiveVisit> allVisits;
  final Future<void> Function(PreventiveVisit visit, String notes) onCompleteVisit;

  const AdminClientsVisitsTab({
    super.key,
    required this.organizations,
    required this.allVisits,
    required this.onCompleteVisit,
  });

  @override
  Widget build(BuildContext context) {
    final plannedVisits =
        allVisits.where((v) => v.status == 'Rejalashtirilgan').toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Rejali 15 kunlik profilaktika tashriflari',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 10),
        if (plannedVisits.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Hozircha rejalashtirilgan tashriflar yo‘q'),
            ),
          )
        else
          ...plannedVisits.map((visit) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            visit.orgName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        Text(
                          AppFormatters.dateShort(visit.scheduledDate),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.blue,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      visit.checklistSummary,
                      style: const TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _completeDialog(context, visit),
                        icon: const Icon(Icons.task_alt),
                        label: const Text('Ko‘rikni yakunlash (+15 kun)'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        const SizedBox(height: 18),
        const Text(
          'Obuna mijozlar ro‘yxati',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 10),
        ...organizations.map((org) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppColors.navy,
                foregroundColor: Colors.white,
                child: Icon(Icons.business),
              ),
              title: Text(
                org.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${org.segment} • ${org.computerCount} ta PC\n${org.address}',
              ),
              isThreeLine: true,
              trailing: StatusPill(
                label: org.plan.name,
                color: AppColors.blue,
                bgColor: AppColors.blueSoft,
              ),
            ),
          );
        }),
      ],
    );
  }

  Future<void> _completeDialog(
    BuildContext context,
    PreventiveVisit visit,
  ) async {
    final notesCtrl = TextEditingController(
      text: 'Antivirus yangilandi, chang tozalandi, printer va zaxira nusxa tekshirildi.',
    );

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Profilaktikani yakunlash'),
        content: TextField(
          controller: notesCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Tekshiruv natijasi',
            helperText: 'Avtomatik ravishda 15 kundan keyingi ko‘rik belgilanadi',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () async {
              await onCompleteVisit(visit, notesCtrl.text.trim());
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Saqlash'),
          ),
        ],
      ),
    );
  }
}
