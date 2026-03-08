class Member {
  final String id;
  final String name;
  final String phone;
  final String email;
  final DateTime joinDate;
  final String membershipPlan;
  final double feesAmount;
  final bool feesPaid;
  final DateTime? lastPaymentDate;
  final bool isActive;

  Member({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.joinDate,
    required this.membershipPlan,
    required this.feesAmount,
    required this.feesPaid,
    this.lastPaymentDate,
    required this.isActive,
  });
}
