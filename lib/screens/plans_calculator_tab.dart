import 'package:material_ui/material_ui.dart';
import '../models/models.dart';
import '../services/savings_calculator.dart';
import '../theme/app_theme.dart';

class PlansCalculatorTab extends StatefulWidget {
  final Organization organization;
  final Future<void> Function(SubscriptionPlan plan) onSelectPlan;

  const PlansCalculatorTab({
    super.key,
    required this.organization,
    required this.onSelectPlan,
  });

  @override
  State<PlansCalculatorTab> createState() => _PlansCalculatorTabState();
}

class _PlansCalculatorTabState extends State<PlansCalculatorTab> {
  late int _computerCount;

  @override
  void initState() {
    super.initState();
    _computerCount = widget.organization.computerCount.clamp(1, 30);
  }

  @override
  Widget build(BuildContext context) {
    final report = SavingsCalculator.calculate(_computerCount);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Interactive Savings Calculator (Slide 6)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calculate, color: AppColors.blue),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Tejamkorlik kalkulyatori',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.blueSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$_computerCount ta PC',
                        style: const TextStyle(
                          color: AppColors.blue,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tashkilotingizdagi kompyuterlar sonini tanlang:',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                Slider(
                  value: _computerCount.toDouble(),
                  min: 1,
                  max: 30,
                  divisions: 29,
                  label: '$_computerCount ta',
                  activeColor: AppColors.blue,
                  onChanged: (v) => setState(() => _computerCount = v.round()),
                ),
                const SizedBox(height: 8),
                _CostBar(
                  label: 'Shtatdagi IT-mutaxassis (maosh + soliq)',
                  amount: report.staffMonthlySom,
                  maxAmount: report.staffMonthlySom,
                  color: const Color(0xFF64748B),
                ),
                const SizedBox(height: 10),
                _CostBar(
                  label: 'Bir martalik chaqiruv ustalar (o‘rtacha)',
                  amount: report.adHocMonthlySom,
                  maxAmount: report.staffMonthlySom > report.adHocMonthlySom
                      ? report.staffMonthlySom
                      : report.adHocMonthlySom,
                  color: AppColors.orange,
                ),
                const SizedBox(height: 10),
                _CostBar(
                  label: 'IT-Abonent «${report.recommendedPlan.name}»',
                  amount: report.itAbonentMonthlySom,
                  maxAmount: report.staffMonthlySom,
                  color: AppColors.blue,
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.successSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Oyiga tejamkorlik: ${AppFormatters.som(report.monthlySavingsVsStaff)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: AppColors.success,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Yiliga ${AppFormatters.som(report.annualSavingsVsStaff)} mablag‘ tejaladi',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.navy,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        const Text(
          'Abonent tariflari tuzilmasi',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Barcha tariflarga cheksiz masofaviy yordam va printer sozlash kiritilgan.',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 12),

        ...SubscriptionPlan.catalog.map((plan) {
          final isActive = widget.organization.planId == plan.id;
          final isRecommended = report.recommendedPlan.id == plan.id;

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(
                color: isActive
                    ? AppColors.blue
                    : (isRecommended ? AppColors.orange : AppColors.border),
                width: isActive || isRecommended ? 2 : 1,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        plan.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (isActive)
                        _PlanBadge(
                          text: 'Faol tarif',
                          color: AppColors.blue,
                          bgColor: AppColors.blueSoft,
                        )
                      else if (isRecommended)
                        _PlanBadge(
                          text: 'Tavsiya',
                          color: AppColors.orange,
                          bgColor: AppColors.orangeSoft,
                        ),
                      const Spacer(),
                      Text(
                        '${AppFormatters.som(plan.monthlyPriceSom)}/oy',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: AppColors.orange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${plan.maxComputers} tagacha kompyuter • Joyiga chiqish: oyiga ${plan.visitsPerMonth} marta',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...plan.features.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 5),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 16,
                            color: AppColors.blue,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              f,
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: isActive
                        ? OutlinedButton.icon(
                            onPressed: null,
                            icon: const Icon(Icons.verified),
                            label: const Text('Joriy tanlangan tarif'),
                          )
                        : ElevatedButton(
                            onPressed: () async {
                              await widget.onSelectPlan(plan);
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '«${plan.name}» tarifi bo‘yicha shartnoma so‘rovi rasmiylashtirildi',
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Text('«${plan.name}» tarifini tanlash'),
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
}

class _CostBar extends StatelessWidget {
  final String label;
  final int amount;
  final int maxAmount;
  final Color color;

  const _CostBar({
    required this.label,
    required this.amount,
    required this.maxAmount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = maxAmount > 0 ? (amount / maxAmount).clamp(0.08, 1.0) : 0.1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
            Text(
              AppFormatters.som(amount),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 10,
            backgroundColor: AppColors.background,
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
      ],
    );
  }
}

class _PlanBadge extends StatelessWidget {
  final String text;
  final Color color;
  final Color bgColor;

  const _PlanBadge({
    required this.text,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
