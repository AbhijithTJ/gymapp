import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../services/firestore_service.dart';

class RenewMembershipScreen extends StatefulWidget {
  final String memberId;
  final Map<String, dynamic> memberData;

  const RenewMembershipScreen({
    super.key,
    required this.memberId,
    required this.memberData,
  });

  @override
  State<RenewMembershipScreen> createState() => _RenewMembershipScreenState();
}

class _RenewMembershipScreenState extends State<RenewMembershipScreen> {
  final _firestoreService = FirestoreService();
  final _transactionIdController = TextEditingController();
  final _feeController = TextEditingController(text: '700');

  late DateTime _selectedExpiryDate;
  String _selectedPaymentMethod = 'cash';
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Check if member is currently active or expired
    final expiryDate = widget.memberData['expiryDate'];
    
    if (expiryDate != null) {
      final currentExpiry = DateTime.parse(expiryDate);
      
      // If member is still active (expiry date is in future), add 30 days to current expiry
      if (currentExpiry.isAfter(DateTime.now())) {
        _selectedExpiryDate = currentExpiry.add(const Duration(days: 30));
      } else {
        // If member is expired, add 30 days from today
        _selectedExpiryDate = DateTime.now().add(const Duration(days: 30));
      }
    } else {
      // If no expiry date, add 30 days from today
      _selectedExpiryDate = DateTime.now().add(const Duration(days: 30));
    }
  }

  @override
  void dispose() {
    _transactionIdController.dispose();
    _feeController.dispose();
    super.dispose();
  }

  Future<void> _selectExpiryDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpiryDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        _selectedExpiryDate = picked;
      });
    }
  }

  Widget _buildStatusBadge() {
    final expiryDate = widget.memberData['expiryDate'];
    bool isExpired = false;
    
    if (expiryDate != null) {
      isExpired = DateTime.parse(expiryDate).isBefore(DateTime.now());
    }
    
    final status = isExpired ? 'Expired' : 'Active';
    final statusColor = isExpired ? Colors.red : Colors.green;
    final statusIcon = isExpired ? Icons.cancel : Icons.check_circle;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.1),
        border: Border.all(color: statusColor),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(statusIcon, size: 18, color: statusColor),
          const SizedBox(width: 8),
          Text(
            status,
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }



  Future<void> _processRenewal() async {
    if (_selectedPaymentMethod == 'google_pay' && _transactionIdController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Transaction ID is required for Google Pay';
      });
      return;
    }

    if (_feeController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter renewal fee';
      });
      return;
    }

    final renewalFee = double.tryParse(_feeController.text);
    if (renewalFee == null) {
      setState(() {
        _errorMessage = 'Please enter valid fee amount';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Add payment record with current date/time
      Map<String, dynamic> paymentData = {
        'memberId': widget.memberId,
        'amount': renewalFee,
        'paymentMethod': _selectedPaymentMethod,
        'transactionId': _selectedPaymentMethod == 'google_pay'
            ? _transactionIdController.text.trim()
            : null,
        'paymentDate': DateTime.now().toIso8601String(),
        'type': 'renewal',
        'expiryDate': _selectedExpiryDate.toIso8601String(),
      };

      await _firestoreService.addPayment(paymentData);

      // Update member expiry date and status
      await _firestoreService.updateMember(widget.memberId, {
        'expiryDate': _selectedExpiryDate.toIso8601String(),
        'status': 'active',
      });

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Membership renewed successfully until ${DateFormat('MMM dd, yyyy').format(_selectedExpiryDate)}',
            ),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Renew Membership'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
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
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Name:'),
                        Text(
                          widget.memberData['name'] ?? 'Unknown',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Current Expiry:'),
                        Text(
                          widget.memberData['expiryDate'] != null
                              ? DateFormat('MMM dd, yyyy')
                                  .format(DateTime.parse(widget.memberData['expiryDate']))
                              : 'N/A',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Status Badge
                    _buildStatusBadge(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Error Message
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  border: Border.all(color: Colors.red),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.red),
                ),
              ),

            // Renewal Details
            Text(
              'Renewal Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),

            // New Expiry Date
            GestureDetector(
              onTap: _isLoading ? null : () => _selectExpiryDate(context),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'New Expiry Date',
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            DateFormat('MMM dd, yyyy').format(_selectedExpiryDate),
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Renewal Fee (Editable)
            Text(
              'Renewal Fee',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Default: ₹700 (Edit if needed)',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.grey,
                          ),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _feeController,
                      enabled: !_isLoading,
                      decoration: const InputDecoration(
                        labelText: 'Amount (₹)',
                        prefixIcon: Icon(Icons.attach_money),
                        hintText: '700',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Payment Method
            Text(
              'Payment Method',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'cash',
                  label: Text('Cash'),
                  icon: Icon(Icons.money),
                ),
                ButtonSegment(
                  value: 'google_pay',
                  label: Text('Google Pay'),
                  icon: Icon(Icons.payment),
                ),
              ],
              selected: {_selectedPaymentMethod},
              onSelectionChanged: _isLoading
                  ? null
                  : (Set<String> newSelection) {
                      setState(() {
                        _selectedPaymentMethod = newSelection.first;
                      });
                    },
            ),
            const SizedBox(height: 24),

            // Transaction ID (for Google Pay)
            if (_selectedPaymentMethod == 'google_pay')
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _transactionIdController,
                    enabled: !_isLoading,
                    decoration: const InputDecoration(
                      labelText: 'Transaction ID (Optional)',
                      prefixIcon: Icon(Icons.receipt),
                      hintText: 'Enter Google Pay transaction ID',
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            const SizedBox(height: 32),

            // Renew Button
            ElevatedButton(
              onPressed: _isLoading ? null : _processRenewal,
              child: _isLoading
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Renew Membership',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
