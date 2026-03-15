import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../services/call_service.dart';
import 'renew_membership_screen.dart';

class FeesDueScreen extends StatefulWidget {
  const FeesDueScreen({super.key});

  @override
  State<FeesDueScreen> createState() => _FeesDueScreenState();
}

class _FeesDueScreenState extends State<FeesDueScreen> {
  final _firestoreService = FirestoreService();
  final _callService = CallService();

  List<Map<String, dynamic>> _categorizeMembers(List<Map<String, dynamic>> members) {
    final now = DateTime.now();
    final dueList = <Map<String, dynamic>>[];

    for (var member in members) {
      final expiryDate = member['expiryDate'];
      if (expiryDate != null) {
        final expiry = DateTime.parse(expiryDate);
        final daysUntilExpiry = expiry.difference(now).inDays;

        // Include expired members and members expiring within 7 days
        if (daysUntilExpiry <= 7) {
          dueList.add({
            ...member,
            'daysUntilExpiry': daysUntilExpiry,
            'isExpired': daysUntilExpiry < 0,
          });
        }
      }
    }

    // Sort: expired first, then by days until expiry
    dueList.sort((a, b) {
      if (a['isExpired'] && !b['isExpired']) return -1;
      if (!a['isExpired'] && b['isExpired']) return 1;
      return a['daysUntilExpiry'].compareTo(b['daysUntilExpiry']);
    });

    return dueList;
  }

  Color _getStatusColor(int daysUntilExpiry) {
    if (daysUntilExpiry < 0) return Colors.red;
    if (daysUntilExpiry == 0) return Colors.orange;
    if (daysUntilExpiry <= 3) return Colors.amber;
    return Colors.yellow;
  }

  String _getStatusText(int daysUntilExpiry) {
    if (daysUntilExpiry < 0) {
      return 'Expired ${(-daysUntilExpiry)} days ago';
    } else if (daysUntilExpiry == 0) {
      return 'Expires Today';
    } else if (daysUntilExpiry == 1) {
      return 'Expires Tomorrow';
    } else {
      return 'Expires in $daysUntilExpiry days';
    }
  }

  Future<void> _makeCall(String phoneNumber, String memberName) async {
    try {
      if (!_callService.isValidPhoneNumber(phoneNumber)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Invalid phone number')),
          );
        }
        return;
      }

      await _callService.makeCall(phoneNumber);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fees Due'),
        elevation: 0,
      ),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: _firestoreService.getMembersStream(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final allMembers = snapshot.data ?? [];
          final dueMembers = _categorizeMembers(allMembers);

          // Count by category
          final expiredCount = dueMembers.where((m) => m['isExpired']).length;
          final expiringCount = dueMembers.where((m) => !m['isExpired']).length;

          if (dueMembers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.check_circle_outline,
                      size: 64,
                      color: Colors.green,
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'All Fees Paid',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'No members with due fees',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Header with stats
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fees Due Summary',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _StatBox(
                              label: 'Expired',
                              value: expiredCount.toString(),
                              color: Colors.red,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatBox(
                              label: 'Expiring Soon',
                              value: expiringCount.toString(),
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatBox(
                              label: 'Total Due',
                              value: dueMembers.length.toString(),
                              color: Colors.amber,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Members list
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: dueMembers.length,
                    itemBuilder: (context, index) {
                      final member = dueMembers[index];
                      final name = member['name'] ?? 'Unknown';
                      final phone = member['phone'] ?? 'N/A';
                      final amount = member['amount'] ?? 0;
                      final expiryDate = DateTime.parse(member['expiryDate']);
                      final daysUntilExpiry = member['daysUntilExpiry'] as int;
                      final isExpired = member['isExpired'] as bool;

                      final statusColor = _getStatusColor(daysUntilExpiry);
                      final statusText = _getStatusText(daysUntilExpiry);

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => RenewMembershipScreen(
                                  memberId: member['id'],
                                  memberData: member,
                                ),
                              ),
                            );
                          },
                          child: Card(
                            elevation: 2,
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    Theme.of(context).cardColor,
                                    Theme.of(context).cardColor.withValues(alpha: 0.8),
                                  ],
                                ),
                                border: Border.all(
                                  color: statusColor.withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        // Avatar
                                        Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                            color: statusColor.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(
                                              color: statusColor,
                                              width: 2,
                                            ),
                                          ),
                                          child: Center(
                                            child: Text(
                                              name.isNotEmpty ? name[0].toUpperCase() : '?',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: statusColor,
                                                fontSize: 18,
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        // Member info
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 4),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.phone,
                                                    size: 12,
                                                    color: Colors.white.withValues(alpha: 0.6),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    phone,
                                                    style: TextStyle(
                                                      color: Colors.white.withValues(alpha: 0.7),
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        // Status badge
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusColor.withValues(alpha: 0.2),
                                            border: Border.all(
                                              color: statusColor,
                                              width: 1.5,
                                            ),
                                            borderRadius: BorderRadius.circular(16),
                                          ),
                                          child: Text(
                                            isExpired ? 'EXPIRED' : 'DUE',
                                            style: TextStyle(
                                              color: statusColor,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 10,
                                            ),
                                          ),
                                        ),
                                        // Call button
                                        if (phone.isNotEmpty && phone != 'N/A')
                                          IconButton(
                                            icon: const Icon(Icons.call, color: Colors.green),
                                            onPressed: () => _makeCall(phone, name),
                                            tooltip: 'Call $name',
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    // Details row
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Fee Amount',
                                              style: TextStyle(
                                                color: Colors.white.withValues(alpha: 0.7),
                                                fontSize: 11,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '₹${amount.toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
                                                color: Colors.green,
                                              ),
                                            ),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              'Expiry Date',
                                              style: TextStyle(
                                                color: Colors.white.withValues(alpha: 0.7),
                                                fontSize: 11,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              DateFormat('MMM dd, yyyy').format(expiryDate),
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                                color: statusColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    // Status message
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: statusColor.withValues(alpha: 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: statusColor.withValues(alpha: 0.3),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            isExpired ? Icons.error : Icons.warning,
                                            size: 16,
                                            color: statusColor,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              statusText,
                                              style: TextStyle(
                                                color: statusColor,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBox({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.5),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 24,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
