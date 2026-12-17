import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class TicketsTab extends StatefulWidget {
  final Organization organization;
  final List<DeviceItem> devices;
  final List<SupportTicket> tickets;
  final Future<String> Function({
    required String category,
    required String urgency,
    required DeviceItem? device,
    required String description,
  }) onSubmitTicket;

  const TicketsTab({
    super.key,
    required this.organization,
    required this.devices,
    required this.tickets,
    required this.onSubmitTicket,
  });

  @override
  State<TicketsTab> createState() => _TicketsTabState();
}

class _TicketsTabState extends State<TicketsTab> {
  String _filter = 'Barchasi';

  @override
  Widget build(BuildContext context) {
    final filtered = _filter == 'Barchasi'
        ? widget.tickets
        : widget.tickets.where((t) => t.status == _filter).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['Barchasi', 'Yangi', 'Jarayonda', 'Hal qilindi']
                  .map((label) {
                final selected = _filter == label;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(label),
                    selected: selected,
                    onSelected: (_) => setState(() => _filter = label),
                    selectedColor: AppColors.blueSoft,
                    labelStyle: TextStyle(
                      color: selected ? AppColors.blue : AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const Center(
                  child: Text(
                    'Bu bo‘limda arizalar yo‘q',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 90),
                  itemCount: filtered.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, idx) {
                    final ticket = filtered[idx];
                    return _TicketCard(ticket: ticket);
                  },
                ),
        ),
      ],
    );
  }
}

class _TicketCard extends StatelessWidget {
  final SupportTicket ticket;

  const _TicketCard({required this.ticket});

  @override
  Widget build(BuildContext context) {
    return Card(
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
                const Spacer(),
                if (ticket.telegramSent)
                  const Tooltip(
                    message: 'Telegram-botga yuborilgan',
                    child: Icon(Icons.send, size: 16, color: AppColors.blue),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              ticket.category,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '💻 ${ticket.deviceName} • ${ticket.urgency}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ticket.description,
              style: const TextStyle(fontSize: 14, color: AppColors.textPrimary),
            ),
            if (ticket.technicianNote.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  'Usta izohi: ${ticket.technicianNote}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.navy,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 10),
            Text(
              'Yaratilgan: ${AppFormatters.dateTimeShort(ticket.createdAt)}',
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

Future<void> showCreateTicketSheet({
  required BuildContext context,
  required List<DeviceItem> devices,
  String initialCategory = 'Masofaviy yordam (15 daq)',
  required Future<String> Function({
    required String category,
    required String urgency,
    required DeviceItem? device,
    required String description,
  }) onSubmit,
}) async {
  final categories = [
    'Masofaviy yordam (15 daq)',
    'Printer/Skaner sozlash',
    'Kassa/Registratura dasturi',
    'Lokal tarmoq va Wi-Fi',
    'Antivirus va xavfsizlik',
    'Bepul audit so‘rovi',
  ];
  final urgencies = ['Shoshilinch', 'O‘rta', 'Rejali'];

  String selectedCategory =
      categories.contains(initialCategory) ? initialCategory : categories.first;
  String selectedUrgency = 'Shoshilinch';
  DeviceItem? selectedDevice = devices.isNotEmpty ? devices.first : null;
  final descController = TextEditingController();
  bool submitting = false;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              20,
              20,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Yangi texnik ariza',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Masofaviy yordam bo‘yicha 15 daqiqa ichida javob beriladi.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    initialValue: selectedCategory,
                    decoration: const InputDecoration(labelText: 'Muammo toifasi'),
                    items: categories
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => selectedCategory = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: selectedUrgency,
                    decoration: const InputDecoration(labelText: 'Muhimlik darajasi'),
                    items: urgencies
                        .map((u) => DropdownMenuItem(value: u, child: Text(u)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModalState(() => selectedUrgency = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  if (devices.isNotEmpty) ...[
                    DropdownButtonFormField<DeviceItem>(
                      initialValue: selectedDevice,
                      decoration: const InputDecoration(labelText: 'Qurilma'),
                      items: devices
                          .map((d) => DropdownMenuItem(
                                value: d,
                                child: Text(
                                  '${d.name} (${d.type})',
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ))
                          .toList(),
                      onChanged: (v) => setModalState(() => selectedDevice = v),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: descController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Muammo tavsifi',
                      hintText: 'Masalan: Printer chop etmayapti yoki 1C xato beryapti...',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: submitting
                          ? null
                          : () async {
                              final text = descController.text.trim();
                              if (text.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Iltimos, muammo tavsifini kiriting'),
                                  ),
                                );
                                return;
                              }
                              setModalState(() => submitting = true);
                              final resultMsg = await onSubmit(
                                category: selectedCategory,
                                urgency: selectedUrgency,
                                device: selectedDevice,
                                description: text,
                              );
                              if (ctx.mounted) Navigator.pop(ctx);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text(resultMsg)),
                                );
                              }
                            },
                      icon: const Icon(Icons.send),
                      label: Text(
                        submitting ? 'Yuborilmoqda...' : 'Arizani yuborish',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
