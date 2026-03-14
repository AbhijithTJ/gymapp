import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';

class CashLedgerScreen extends StatefulWidget {
  const CashLedgerScreen({super.key});

  @override
  State<CashLedgerScreen> createState() => _CashLedgerScreenState();
}

class _CashLedgerScreenState extends State<CashLedgerScreen> {
  final _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Cash Ledger'),
        elevation: 0,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _firestoreService.getMembersStream(),
        builder: (context, memberSnapshot) {
          if (memberSnapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (memberSnapshot.hasError) {
            return Center(child: Text('Error: ${memberSnapshot.error}'));
          }

          final members = memberSnapshot.data ?? [];

          return SingleChildScrollView(
            child: Column(
              children: [
                // Summary Cards
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FutureBuilder<double>(
                        future: _getTotalRevenue(),
                        builder: (context, snapshot) {
                          final total = snapshot.data ?? 0;
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Total Revenue',
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          color: Colors.grey,
                                        ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '₹${total.toStringAsFixed(2)}',
                                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Theme.of(context).colorScheme.primary,
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                // Payment Details List
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Payment Details',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                FutureBuilder<List<Map<String, dynamic>>>(
                  future: _getAllPayments(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.all(32),
                        child: CircularProgressIndicator(),
                      );
                    }

                    if (snapshot.hasError) {
                      return Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text('Error: ${snapshot.error}'),
                      );
                    }

                    final payments = snapshot.data ?? [];

                    if (payments.isEmpty) {
                      return Padding(
                        padding: const EdgeInsets.all(32),
                        child: Column(
                          children: [
                            Icon(
                              Icons.receipt_long_outlined,
                              size: 64,
                              color: Colors.grey.withValues(alpha: 0.5),
                            ),
                            const SizedBox(height: 16),
                            const Text('No payments recorded'),
                          ],
                        ),
                      );
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: payments.length,
                      itemBuilder: (context, index) {
                        final payment = payments[index];
                        return _PaymentCard(
                          payment: payment,
                          memberName: _getMemberName(payment['memberId'], members),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _getAllPayments() async {
    try {
      final members = await _firestoreService.getAllMembers();
      List<Map<String, dynamic>> allPayments = [];

      for (var member in members) {
        final payments = await _firestoreService.getPaymentHistory(member['id']);
        allPayments.addAll(payments);
      }

      // Sort by payment date descending
      allPayments.sort((a, b) {
        final dateA = DateTime.parse(a['paymentDate'] ?? DateTime.now().toIso8601String());
        final dateB = DateTime.parse(b['paymentDate'] ?? DateTime.now().toIso8601String());
        return dateB.compareTo(dateA);
      });

      return allPayments;
    } catch (e) {
      throw 'Error fetching payments: $e';
    }
  }

  Future<double> _getTotalRevenue() async {
    try {
      final payments = await _getAllPayments();
      double total = 0;
      for (var payment in payments) {
        total += (payment['amount'] ?? 0).toDouble();
      }
      return total;
    } catch (e) {
      return 0;
    }
  }

  String _getMemberName(String memberId, List<Map<String, dynamic>> members) {
    try {
      final member = members.firstWhere((m) => m['id'] == memberId);
      return member['name'] ?? 'Unknown';
    } catch (e) {
      return 'Unknown';
    }
  }
}

class _PaymentCard extends StatelessWidget {
  final Map<String, dynamic> payment;
  final String memberName;

  const _PaymentCard({
    required this.payment,
    required this.memberName,
  });

  @override
  Widget build(BuildContext context) {
    final amount = payment['amount'] ?? 0;
    final paymentMethod = payment['paymentMethod'] ?? 'cash';
    final paymentDate = DateTime.parse(payment['paymentDate'] ?? DateTime.now().toIso8601String());
    final type = payment['type'] ?? 'renewal';
    final transactionId = payment['transactionId'];
    final expiryDate = payment['expiryDate'];

    final methodColor = paymentMethod == 'cash' ? Colors.green : Colors.blue;
    final methodIcon = paymentMethod == 'cash' ? Icons.money : Icons.payment;
    final typeLabel = type == 'initial' ? 'New Member' : 'Renewal';
    final typeBgColor = type == 'initial' ? Colors.purple : Colors.blue;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        memberName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM dd, yyyy - hh:mm a').format(paymentDate),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '₹${amount.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: typeBgColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        typeLabel,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: typeBgColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(methodIcon, size: 18, color: methodColor),
                const SizedBox(width: 8),
                Text(
                  paymentMethod == 'cash' ? 'Cash' : 'Google Pay',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: methodColor,
                  ),
                ),
                if (transactionId != null && transactionId.isNotEmpty) ...[
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      'TXN: ${transactionId.length > 8 ? transactionId.substring(0, 8) + '...' : transactionId}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.withValues(alpha: 0.7),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
            if (expiryDate != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(
                    'Expires: ${DateFormat('MMM dd, yyyy').format(DateTime.parse(expiryDate))}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
