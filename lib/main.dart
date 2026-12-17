import 'package:material_ui/material_ui.dart';
import 'data/database_helper.dart';
import 'models/models.dart';
import 'screens/admin_screen.dart';
import 'screens/client_dashboard_tab.dart';
import 'screens/devices_visits_tab.dart';
import 'screens/plans_calculator_tab.dart';
import 'screens/settings_sheet.dart';
import 'screens/tickets_tab.dart';
import 'services/telegram_service.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ItAbonentApp());
}

class ItAbonentApp extends StatelessWidget {
  const ItAbonentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'IT-Abonent',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(),
      home: const HomeShell(),
    );
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final _db = DatabaseHelper.instance;
  final _settings = AppSettingsService();

  bool _loading = true;
  bool _isAdminMode = false;
  int _tabIndex = 0;

  List<Organization> _organizations = [];
  late Organization _activeOrg;
  List<DeviceItem> _orgDevices = [];
  List<SupportTicket> _orgTickets = [];
  List<PreventiveVisit> _orgVisits = [];
  List<SupportTicket> _allTickets = [];
  List<PreventiveVisit> _allVisits = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final isAdmin = await _settings.isAdminMode();
    final activeOrgId = await _settings.getActiveOrgId();
    final orgs = await _db.getOrganizations();
    final active = orgs.firstWhere(
      (o) => o.id == activeOrgId,
      orElse: () => orgs.first,
    );

    final orgDevices = await _db.getDevices(orgId: active.id);
    final orgTickets = await _db.getTickets(orgId: active.id);
    final orgVisits = await _db.getVisits(orgId: active.id);
    final allTickets = await _db.getTickets();
    final allVisits = await _db.getVisits();

    if (!mounted) return;
    setState(() {
      _isAdminMode = isAdmin;
      _organizations = orgs;
      _activeOrg = active;
      _orgDevices = orgDevices;
      _orgTickets = orgTickets;
      _orgVisits = orgVisits;
      _allTickets = allTickets;
      _allVisits = allVisits;
      _loading = false;
    });
  }

  Future<String> _submitTicket({
    required String category,
    required String urgency,
    required DeviceItem? device,
    required String description,
  }) async {
    final deviceName = device?.name ?? 'Umumiy tashkilot tizimi';
    final tgResult = await _settings.sendTicketNotification(
      orgName: _activeOrg.name,
      category: category,
      urgency: urgency,
      deviceName: deviceName,
      description: description,
    );

    await _db.insertTicket(
      SupportTicket(
        orgId: _activeOrg.id,
        orgName: _activeOrg.name,
        deviceId: device?.id,
        deviceName: deviceName,
        category: category,
        urgency: urgency,
        description: description,
        status: 'Yangi',
        createdAt: DateTime.now(),
        telegramSent: tgResult.success,
      ),
    );
    await _loadData();
    return tgResult.message;
  }

  void _openSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SettingsSheet(
        settingsService: _settings,
        organizations: _organizations,
        activeOrg: _activeOrg,
        isAdminMode: _isAdminMode,
        onRoleChanged: (isAdmin) async {
          await _settings.setAdminMode(isAdmin);
          setState(() => _tabIndex = 0);
          await _loadData();
        },
        onOrgChanged: (orgId) async {
          await _settings.setActiveOrgId(orgId);
          await _loadData();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'IT-Abonent',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
            ),
            Text(
              _isAdminMode ? 'Usta / Admin paneli' : _activeOrg.name,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withValues(alpha: 0.78),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: ActionChip(
              label: Text(
                _isAdminMode ? 'Usta' : 'Mijoz',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
              backgroundColor:
                  _isAdminMode ? AppColors.orange : AppColors.blue,
              side: BorderSide.none,
              onPressed: () async {
                final next = !_isAdminMode;
                await _settings.setAdminMode(next);
                setState(() => _tabIndex = 0);
                await _loadData();
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Sozlamalar',
            onPressed: _openSettings,
          ),
        ],
      ),
      body: _isAdminMode ? _buildAdminBody() : _buildClientBody(),
      floatingActionButton: (!_isAdminMode && _tabIndex == 1)
          ? FloatingActionButton.extended(
              backgroundColor: AppColors.orange,
              foregroundColor: Colors.white,
              onPressed: () => showCreateTicketSheet(
                context: context,
                devices: _orgDevices,
                onSubmit: _submitTicket,
              ),
              icon: const Icon(Icons.add),
              label: const Text('Yangi ariza'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: _isAdminMode
            ? const [
                NavigationDestination(
                  icon: Icon(Icons.assignment_outlined),
                  selectedIcon: Icon(Icons.assignment),
                  label: 'Navbat',
                ),
                NavigationDestination(
                  icon: Icon(Icons.business_outlined),
                  selectedIcon: Icon(Icons.business),
                  label: 'Profilaktika',
                ),
              ]
            : const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  selectedIcon: Icon(Icons.dashboard),
                  label: 'Asosiy',
                ),
                NavigationDestination(
                  icon: Icon(Icons.support_agent_outlined),
                  selectedIcon: Icon(Icons.support_agent),
                  label: 'Arizalar',
                ),
                NavigationDestination(
                  icon: Icon(Icons.devices_outlined),
                  selectedIcon: Icon(Icons.devices),
                  label: 'Texnika',
                ),
                NavigationDestination(
                  icon: Icon(Icons.workspace_premium_outlined),
                  selectedIcon: Icon(Icons.workspace_premium),
                  label: 'Tariflar',
                ),
              ],
      ),
    );
  }

  Widget _buildClientBody() {
    switch (_tabIndex) {
      case 0:
        return ClientDashboardTab(
          organization: _activeOrg,
          devices: _orgDevices,
          tickets: _orgTickets,
          visits: _orgVisits,
          onCreateTicket: () => showCreateTicketSheet(
            context: context,
            devices: _orgDevices,
            onSubmit: _submitTicket,
          ),
          onRequestFreeAudit: () => showCreateTicketSheet(
            context: context,
            devices: _orgDevices,
            initialCategory: 'Bepul audit so‘rovi',
            onSubmit: _submitTicket,
          ),
          onOpenCalculator: () => setState(() => _tabIndex = 3),
          onOpenVisits: () => setState(() => _tabIndex = 2),
        );
      case 1:
        return TicketsTab(
          organization: _activeOrg,
          devices: _orgDevices,
          tickets: _orgTickets,
          onSubmitTicket: _submitTicket,
        );
      case 2:
        return DevicesVisitsTab(
          organization: _activeOrg,
          devices: _orgDevices,
          visits: _orgVisits,
          onAddDevice: (d) async {
            await _db.insertDevice(d);
            await _loadData();
          },
          onChangeDeviceStatus: (id, status) async {
            await _db.updateDeviceStatus(id, status);
            await _loadData();
          },
          onDeleteDevice: (id) async {
            await _db.deleteDevice(id);
            await _loadData();
          },
        );
      default:
        return PlansCalculatorTab(
          organization: _activeOrg,
          onSelectPlan: (plan) async {
            await _db.updateOrganizationPlan(_activeOrg.id, plan.id);
            await _submitTicket(
              category: 'Bepul audit so‘rovi',
              urgency: 'Rejali',
              device: null,
              description:
                  '«${plan.name}» (${AppFormatters.som(plan.monthlyPriceSom)}/oy) tarifi bo‘yicha shartnoma va sozlash so‘rovi.',
            );
          },
        );
    }
  }

  Widget _buildAdminBody() {
    switch (_tabIndex) {
      case 0:
        return AdminQueueTab(
          allTickets: _allTickets,
          onAcceptTicket: (id) async {
            await _db.acceptTicket(
              id,
              note: 'Usta masofaviy ulanishni boshladi.',
            );
            await _loadData();
          },
          onResolveTicket: (id, note) async {
            await _db.resolveTicket(id, note);
            await _loadData();
          },
        );
      default:
        return AdminClientsVisitsTab(
          organizations: _organizations,
          allVisits: _allVisits,
          onCompleteVisit: (visit, notes) async {
            if (visit.id == null) return;
            await _db.completeVisit(
              visit.id!,
              notes,
              orgId: visit.orgId,
              orgName: visit.orgName,
            );
            await _loadData();
          },
        );
    }
  }
}
