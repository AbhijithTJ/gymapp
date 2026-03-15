import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import '../services/call_service.dart';
import '../utils/role_utils.dart';
import 'member_qr_screen.dart';
import 'edit_member_screen.dart';
import 'renew_membership_screen.dart';

class MemberDetailsScreen extends StatefulWidget {
  final String? memberId;
  final Map<String, dynamic>? memberData;

  const MemberDetailsScreen({
    super.key,
    this.memberId,
    this.memberData,
  });

  @override
  State<MemberDetailsScreen> createState() => _MemberDetailsScreenState();
}

class _MemberDetailsScreenState extends State<MemberDetailsScreen> {
  final _firestoreService = FirestoreService();
  final _callService = CallService();
  late final String _memberId;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _memberId = widget.memberId ?? '';
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    final isAdmin = await RoleUtils.isAdmin();
    setState(() {
      _isAdmin = isAdmin;
    });
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Member'),
          content: const Text(
            'Are you sure you want to delete this member? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _deleteMember();
              },
              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteMember() async {
    try {
      await _firestoreService.deleteMember(_memberId);
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Member deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting member: $e')),
        );
      }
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
    final dateFormat = DateFormat('MMM dd, yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Member Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              // Get current member data from stream
              _firestoreService.getMemberStream(_memberId).first.then((member) {
                if (member != null && mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => RenewMembershipScreen(
                        memberId: _memberId,
                        memberData: member,
                      ),
                    ),
                  ).then((renewed) {
                    if (renewed == true) {
                      setState(() {});
                    }
                  });
                }
              });
            },
          ),
          if (_isAdmin)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditMemberScreen(
                      memberId: _memberId,
                      memberData: widget.memberData ?? {},
                    ),
                  ),
                ).then((updated) {
                  if (updated == true) {
                    setState(() {});
                  }
                });
              },
            ),
          if (_isAdmin)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _showDeleteConfirmation(context),
            ),
        ],
      ),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _firestoreService.getMemberStream(_memberId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final member = snapshot.data ?? widget.memberData;
          if (member == null) {
            return const Center(child: Text('Member not found'));
          }

          final name = member['name'] ?? 'Unknown';
          final email = member['email'] ?? 'N/A';
          final phone = member['phone'] ?? 'N/A';
          final status = member['status'] ?? 'active';
          final membershipType = member['membershipType'] ?? 'basic';
          final joinDate = member['joinDate'] != null
              ? DateTime.parse(member['joinDate'])
              : DateTime.now();
          final expiryDate = member['expiryDate'] != null
              ? DateTime.parse(member['expiryDate'])
              : DateTime.now();
          final qrCode = member['qrCode'] ?? '';

          return SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Theme.of(context).colorScheme.primary,
                        Theme.of(context).colorScheme.secondary,
                      ],
                    ),
                  ),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.person,
                          size: 60,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: status == 'active' ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status == 'active'
                              ? 'Active Member'
                              : 'Inactive',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Icon(
                                Icons.phone,
                                color: Theme.of(context).colorScheme.primary,
                                size: 28,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Phone Number',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.white.withValues(alpha: 0.7),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      phone,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.call, color: Colors.green),
                                onPressed: () {
                                  if (phone.isNotEmpty) {
                                    _makeCall(phone, name);
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('No phone number available')),
                                    );
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _InfoCard(
                        icon: Icons.location_on,
                        title: 'Address',
                        value: member['address'] ?? 'N/A',
                      ),
                      const SizedBox(height: 12),
                      _InfoCard(
                        icon: Icons.attach_money,
                        title: 'Membership Amount',
                        value: '₹${(member['amount'] ?? 0).toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 12),
                      _InfoCard(
                        icon: Icons.calendar_today,
                        title: 'Join Date',
                        value: dateFormat.format(joinDate),
                      ),
                      const SizedBox(height: 12),
                      _InfoCard(
                        icon: Icons.card_membership,
                        title: 'Membership Plan',
                        value: membershipType.toUpperCase(),
                      ),
                      const SizedBox(height: 12),
                      _InfoCard(
                        icon: Icons.event,
                        title: 'Expiry Date',
                        value: dateFormat.format(expiryDate),
                        valueColor: expiryDate.isBefore(DateTime.now())
                            ? Colors.red
                            : Colors.green,
                      ),
                      const SizedBox(height: 24),
                      if (qrCode.isNotEmpty)
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => MemberQRScreen(
                                  qrCode: qrCode,
                                  memberName: name,
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.qr_code),
                          label: const Text('Show QR Code'),
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                    ],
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

class _InfoCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color? valueColor;

  const _InfoCard({
    required this.icon,
    required this.title,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(
              icon,
              color: Theme.of(context).colorScheme.primary,
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: valueColor,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
