import '../models/member.dart';

class DummyData {
  static List<Member> getMembers() {
    return [
      Member(
        id: '001',
        name: 'John Doe',
        phone: '+1 234 567 8900',
        email: 'john.doe@email.com',
        joinDate: DateTime(2024, 1, 15),
        membershipPlan: 'Premium',
        feesAmount: 99.99,
        feesPaid: true,
        lastPaymentDate: DateTime(2024, 3, 1),
        isActive: true,
      ),
      Member(
        id: '002',
        name: 'Sarah Smith',
        phone: '+1 234 567 8901',
        email: 'sarah.smith@email.com',
        joinDate: DateTime(2024, 2, 10),
        membershipPlan: 'Basic',
        feesAmount: 49.99,
        feesPaid: false,
        lastPaymentDate: DateTime(2024, 2, 1),
        isActive: true,
      ),
      Member(
        id: '003',
        name: 'Mike Johnson',
        phone: '+1 234 567 8902',
        email: 'mike.j@email.com',
        joinDate: DateTime(2023, 12, 5),
        membershipPlan: 'Premium',
        feesAmount: 99.99,
        feesPaid: true,
        lastPaymentDate: DateTime(2024, 3, 5),
        isActive: true,
      ),
      Member(
        id: '004',
        name: 'Emily Davis',
        phone: '+1 234 567 8903',
        email: 'emily.d@email.com',
        joinDate: DateTime(2024, 1, 20),
        membershipPlan: 'Standard',
        feesAmount: 69.99,
        feesPaid: false,
        lastPaymentDate: DateTime(2024, 1, 20),
        isActive: true,
      ),
      Member(
        id: '005',
        name: 'Chris Wilson',
        phone: '+1 234 567 8904',
        email: 'chris.w@email.com',
        joinDate: DateTime(2024, 2, 28),
        membershipPlan: 'Basic',
        feesAmount: 49.99,
        feesPaid: true,
        lastPaymentDate: DateTime(2024, 3, 1),
        isActive: true,
      ),
    ];
  }
}
