import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';

class MemberSuccessScreen extends StatelessWidget {
  final Map<String, dynamic> memberData;

  const MemberSuccessScreen({
    super.key,
    required this.memberData,
  });

  void _shareDetails(BuildContext context) {
    final name = memberData['name'] ?? 'Member';
    final phone = memberData['phone'] ?? '';
    final joinDate = memberData['joinDate'] != null
        ? DateFormat('MMM dd, yyyy').format(DateTime.parse(memberData['joinDate']))
        : '';
    final expiryDate = memberData['expiryDate'] != null
        ? DateFormat('MMM dd, yyyy').format(DateTime.parse(memberData['expiryDate']))
        : '';
    final membershipType = memberData['membershipType']?.toUpperCase() ?? 'BASIC';
    final amount = memberData['amount'] ?? 0;

    final message = '''
GYM MEMBERSHIP CONFIRMATION

Name: $name
Phone: $phone
Membership Type: $membershipType
Fee: ₹${amount.toStringAsFixed(2)}
Join Date: $joinDate
Expiry Date: $expiryDate

Thank you for joining!
    ''';

    Share.share(message, subject: 'Gym Membership - $name');
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final name = memberData['name'] ?? 'Unknown';
    final phone = memberData['phone'] ?? 'N/A';
    final membershipType = memberData['membershipType'] ?? 'basic';
    final amount = memberData['amount'] ?? 0;
    final qrCode = memberData['qrCode'] ?? '';
    final joinDate = memberData['joinDate'] != null
        ? DateTime.parse(memberData['joinDate'])
        : DateTime.now();
    final expiryDate = memberData['expiryDate'] != null
        ? DateTime.parse(memberData['expiryDate'])
        : DateTime.now();

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Success Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.green.withValues(alpha: 0.8),
                    Colors.green,
                  ],
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 80,
                    color: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Registration Successful!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Member Info Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Member Information',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          _InfoRow('Name', name),
                          _InfoRow('Phone', phone),
                          _InfoRow('Type', membershipType.toUpperCase()),
                          _InfoRow('Fee', '₹${amount.toStringAsFixed(2)}'),
                          _InfoRow('Valid Till', dateFormat.format(expiryDate)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // QR Code
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Text(
                            'Your QR Code',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: QrImageView(
                              data: qrCode,
                              version: QrVersions.auto,
                              size: 180,
                              gapless: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  ElevatedButton.icon(
                    onPressed: () => _shareDetails(context),
                    icon: const Icon(Icons.share),
                    label: const Text('Share Details'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                      backgroundColor: Colors.blue,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    },
                    icon: const Icon(Icons.home),
                    label: const Text('Back to Dashboard'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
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

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
