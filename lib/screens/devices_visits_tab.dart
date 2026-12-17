import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class DevicesVisitsTab extends StatefulWidget {
  final Organization organization;
  final List<DeviceItem> devices;
  final List<PreventiveVisit> visits;
  final Future<void> Function(DeviceItem device) onAddDevice;
  final Future<void> Function(int deviceId, String newStatus) onChangeDeviceStatus;
  final Future<void> Function(int deviceId) onDeleteDevice;

  const DevicesVisitsTab({
    super.key,
    required this.organization,
    required this.devices,
    required this.visits,
    required this.onAddDevice,
    required this.onChangeDeviceStatus,
    required this.onDeleteDevice,
  });

  @override
  State<DevicesVisitsTab> createState() => _DevicesVisitsTabState();
}

class _DevicesVisitsTabState extends State<DevicesVisitsTab> {
  int _segment = 0; // 0 = Texnikalar, 1 = Profilaktika

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: SegmentedButton<int>(
            segments: [
              ButtonSegment(
                value: 0,
                icon: const Icon(Icons.computer),
                label: Text('Texnikalar (${widget.devices.length})'),
              ),
              ButtonSegment(
                value: 1,
                icon: const Icon(Icons.event_repeat),
                label: Text('Profilaktika (${widget.visits.length})'),
              ),
            ],
            selected: {_segment},
            onSelectionChanged: (s) => setState(() => _segment = s.first),
          ),
        ),
        Expanded(
          child: _segment == 0 ? _buildDevicesList() : _buildVisitsList(),
        ),
      ],
    );
  }

  Widget _buildDevicesList() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${widget.organization.name} qurilmalari',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: AppColors.navy,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: _showAddDeviceDialog,
              icon: const Icon(Icons.add),
              label: const Text('Qo‘shish'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (widget.devices.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('Hozircha qurilmalar qo‘shilmagan')),
            ),
          )
        else
          ...widget.devices.map((device) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                leading: CircleAvatar(
                  backgroundColor: AppColors.blueSoft,
                  foregroundColor: AppColors.blue,
                  child: Icon(_iconForType(device.type)),
                ),
                title: Text(
                  device.name,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 3),
                    Text('${device.type} • ${device.location}'),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        StatusPill.forDeviceStatus(device.status),
                        const SizedBox(width: 8),
                        Text(
                          'Tekshiruv: ${device.lastChecked}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'delete' && device.id != null) {
                      widget.onDeleteDevice(device.id!);
                    } else if (device.id != null) {
                      widget.onChangeDeviceStatus(device.id!, value);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'Soz', child: Text('Holat: Soz')),
                    PopupMenuItem(
                      value: 'Profilaktika kerak',
                      child: Text('Holat: Profilaktika kerak'),
                    ),
                    PopupMenuItem(
                      value: 'Ta’mirda',
                      child: Text('Holat: Ta’mirda'),
                    ),
                    PopupMenuDivider(),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text(
                        'O‘chirish',
                        style: TextStyle(color: AppColors.danger),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildVisitsList() {
    if (widget.visits.isEmpty) {
      return const Center(child: Text('Profilaktika tashriflari yo‘q'));
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: widget.visits.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final visit = widget.visits[index];
        final done = visit.status == 'Bajarildi';
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusPill(
                      label: visit.status,
                      color: done ? AppColors.success : AppColors.blue,
                      bgColor:
                          done ? AppColors.successSoft : AppColors.blueSoft,
                      icon: done ? Icons.check_circle : Icons.calendar_today,
                    ),
                    const Spacer(),
                    Text(
                      AppFormatters.dateShort(visit.scheduledDate),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.navy,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  visit.checklistSummary,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Mas’ul usta: ${visit.technicianName}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (visit.notes.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Hisobot: ${visit.notes}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.success,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'Printer':
        return Icons.print_outlined;
      case 'Kassa':
        return Icons.point_of_sale_outlined;
      case 'Shtrix-skaner':
        return Icons.qr_code_scanner;
      case 'Router':
        return Icons.router_outlined;
      default:
        return Icons.computer;
    }
  }

  Future<void> _showAddDeviceDialog() async {
    final nameCtrl = TextEditingController();
    final locCtrl = TextEditingController();
    String selectedType = 'Kompyuter';
    final types = ['Kompyuter', 'Printer', 'Kassa', 'Shtrix-skaner', 'Router'];

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlg) => AlertDialog(
          title: const Text('Yangi texnika qo‘shish'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Qurilma nomi',
                  hintText: 'Masalan: Dell OptiPlex #4',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: selectedType,
                decoration: const InputDecoration(labelText: 'Turi'),
                items: types
                    .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setDlg(() => selectedType = v);
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: locCtrl,
                decoration: const InputDecoration(
                  labelText: 'Joylashuvi',
                  hintText: 'Masalan: 1-qavat, Registratura',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Bekor qilish'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                await widget.onAddDevice(
                  DeviceItem(
                    orgId: widget.organization.id,
                    name: nameCtrl.text.trim(),
                    type: selectedType,
                    location: locCtrl.text.trim().isEmpty
                        ? 'Asosiy xona'
                        : locCtrl.text.trim(),
                    status: 'Soz',
                    lastChecked: 'Bugun',
                  ),
                );
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Saqlash'),
            ),
          ],
        ),
      ),
    );
  }
}
