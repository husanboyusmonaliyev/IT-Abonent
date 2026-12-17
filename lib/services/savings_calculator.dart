import '../models/models.dart';

class SavingsReport {
  final int computerCount;
  final SubscriptionPlan recommendedPlan;
  final int itAbonentMonthlySom;
  final int staffMonthlySom;
  final int adHocMonthlySom;
  final int monthlySavingsVsStaff;
  final int annualSavingsVsStaff;
  final int monthlySavingsVsAdHoc;

  const SavingsReport({
    required this.computerCount,
    required this.recommendedPlan,
    required this.itAbonentMonthlySom,
    required this.staffMonthlySom,
    required this.adHocMonthlySom,
    required this.monthlySavingsVsStaff,
    required this.annualSavingsVsStaff,
    required this.monthlySavingsVsAdHoc,
  });
}

class SavingsCalculator {
  /// Computes cost comparison based on Slide 6 & Slide 8 of IT-Abonent PDF:
  /// - 10 computers: Staff = 8,500,000 so'm, Ad-hoc = 3,200,000 so'm,
  ///   IT-Abonent Standart = 2,000,000 so'm -> 6,500,000 so'm savings/month.
  static SavingsReport calculate(int computerCount) {
    final count = computerCount.clamp(1, 30);

    final SubscriptionPlan plan;
    final int abonentPrice;
    if (count <= 5) {
      plan = SubscriptionPlan.byId('start');
      abonentPrice = plan.monthlyPriceSom;
    } else if (count <= 10) {
      plan = SubscriptionPlan.byId('standart');
      abonentPrice = plan.monthlyPriceSom;
    } else if (count <= 20) {
      plan = SubscriptionPlan.byId('biznes');
      abonentPrice = plan.monthlyPriceSom;
    } else {
      plan = SubscriptionPlan.byId('biznes');
      // Above 20 computers: Biznes base + 150,000 so'm per extra PC
      abonentPrice = plan.monthlyPriceSom + ((count - 20) * 150000);
    }

    // Staff IT specialist baseline (salary + taxes): 8,500,000 so'm/month up to 15 PCs
    final staffCost = count <= 15
        ? 8500000
        : 8500000 + ((count - 15) * 200000);

    // One-time callout technicians average: 320,000 so'm per PC/month (3.2M at 10 PCs)
    final adHocCost = count * 320000;

    final vsStaff = staffCost - abonentPrice;
    final vsAdHoc = adHocCost - abonentPrice;

    return SavingsReport(
      computerCount: count,
      recommendedPlan: plan,
      itAbonentMonthlySom: abonentPrice,
      staffMonthlySom: staffCost,
      adHocMonthlySom: adHocCost,
      monthlySavingsVsStaff: vsStaff > 0 ? vsStaff : 0,
      annualSavingsVsStaff: vsStaff > 0 ? vsStaff * 12 : 0,
      monthlySavingsVsAdHoc: vsAdHoc,
    );
  }
}
