import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/telegram_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class SettingsSheet extends StatefulWidget {
  final AppSettingsService settingsService;
  final List<Organization> organizations;
  final Organization activeOrg;
  final bool isAdminMode;
  final Future<void> Function(bool isAdmin) onRoleChanged;
  final Future<void> Function(int orgId) onOrgChanged;

  const SettingsSheet({
    super.key,
    required this.settingsService,
    required this.organizations,
    required this.activeOrg,
    required this.isAdminMode,
    required this.onRoleChanged,
    required this.onOrgChanged,
  });

  @override
  State<SettingsSheet> createState() => _SettingsSheetState();
}

class _SettingsSheetState extends State<SettingsSheet> {
  final _tokenCtrl = TextEditingController();
  final _chatCtrl = TextEditingController();
  String _testStatus = '';
  bool _testing = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cfg = await widget.settingsService.getTelegramConfig();
    if (mounted) {
      setState(() {
        _tokenCtrl.text = cfg.token;
        _chatCtrl.text = cfg.chatId;
      });
    }
  }

  @override
  void dispose() {
    _tokenCtrl.dispose();
    _chatCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        20,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Sozlamalar va rejim',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'Usta / Admin rejimi',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text(
                'Arizalar navbati va mijozlar profilaktikasini boshqarish',
              ),
              value: widget.isAdminMode,
              activeThumbColor: AppColors.orange,
              onChanged: (v) async {
                await widget.onRoleChanged(v);
                if (context.mounted) Navigator.pop(context);
              },
            ),
            const Divider(height: 24),
            DropdownButtonFormField<int>(
              initialValue: widget.activeOrg.id,
              decoration: const InputDecoration(
                labelText: 'Faol tashkilot (Demo profil)',
              ),
              items: widget.organizations
                  .map(
                    (o) => DropdownMenuItem(
                      value: o.id,
                      child: Text('${o.name} (${o.plan.name})'),
                    ),
                  )
                  .toList(),
              onChanged: (id) async {
                if (id != null) {
                  await widget.onOrgChanged(id);
                  if (context.mounted) Navigator.pop(context);
                }
              },
            ),
            const Divider(height: 28),
            const Text(
              'Telegram-bot integratsiyasi (ixtiyoriy)',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Token va Chat ID kiritilsa, har bir yangi ariza avtomatik ravishda Telegram-guruh yoki ustaga yuboriladi.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tokenCtrl,
              decoration: const InputDecoration(
                labelText: 'Bot Token',
                hintText: '123456:ABC-DEF...',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _chatCtrl,
              decoration: const InputDecoration(
                labelText: 'Chat ID',
                hintText: '-1001234567890 yoki shaxsiy ID',
              ),
            ),
            if (_testStatus.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                _testStatus,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.blue,
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _testing
                        ? null
                        : () async {
                            setState(() => _testing = true);
                            final res = await widget.settingsService
                                .testBotConnection(_tokenCtrl.text);
                            if (mounted) {
                              setState(() {
                                _testing = false;
                                _testStatus = res.message;
                              });
                            }
                          },
                    child: Text(_testing ? 'Tekshirilmoqda...' : 'Tekshirish'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      await widget.settingsService.saveTelegramConfig(
                        _tokenCtrl.text,
                        _chatCtrl.text,
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Telegram sozlamalari saqlandi'),
                          ),
                        );
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Saqlash'),
                  ),
                ),
              ],
            ),
            const Divider(height: 28),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.privacy_tip_outlined, color: AppColors.blue),
              title: const Text('Maxfiylik siyosati'),
              subtitle: const Text('Play Market talabi asosidagi ma’lumotlar siyosati'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(context);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const PrivacyPolicyScreen(),
                  ),
                );
              },
            ),
            const ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.info_outline, color: AppColors.navy),
              title: Text('IT-Abonent v1.0.0'),
              subtitle: Text('Kichik tashkilotlar uchun texnik autsorsing platformasi'),
            ),
          ],
        ),
      ),
    );
  }
}
