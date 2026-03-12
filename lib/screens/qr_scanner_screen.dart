import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:intl/intl.dart';
import '../services/firestore_service.dart';
import 'member_details_screen.dart';

class QRScannerScreen extends StatefulWidget {
  const QRScannerScreen({super.key});

  @override
  State<QRScannerScreen> createState() => _QRScannerScreenState();
}

class _QRScannerScreenState extends State<QRScannerScreen> {
  final MobileScannerController controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.noDuplicates,
  );
  final _firestoreService = FirestoreService();
  
  bool _showMemberInfo = false;
  Map<String, dynamic>? _scannedMember;
  String? _scannedMemberId;
  bool _isProcessing = false;
  bool _attendanceMarked = false;

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void _handleBarcode(BarcodeCapture capture) async {
    if (_isProcessing || _showMemberInfo) return;

    final List<Barcode> barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final String? code = barcodes.first.rawValue;
    if (code == null || code.isEmpty) return;

    _isProcessing = true;
    controller.stop();

    try {
      // Try to find member by QR code
      final member = await _firestoreService.getMemberByQRCode(code);
      
      if (mounted) {
        // Check if membership is expired or expiring soon
        if (member != null) {
          final expiryDate = member['expiryDate'];
          if (expiryDate != null) {
            final expiry = DateTime.parse(expiryDate);
            final daysUntilExpiry = expiry.difference(DateTime.now()).inDays;
            
            // Show alert if expired or expiring within 3 days
            if (daysUntilExpiry <= 3) {
              _showExpiryAlert(member, daysUntilExpiry);
              return;
            }
          }
        }
        
        setState(() {
          _showMemberInfo = true;
          _scannedMember = member;
          _scannedMemberId = member?['id'];
          _isProcessing = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
        _resetScanner();
      }
    }
  }

  void _showExpiryAlert(Map<String, dynamic> member, int daysUntilExpiry) {
    final name = member['name'] ?? 'Unknown';
    final expiryDate = DateTime.parse(member['expiryDate']);
    final isExpired = daysUntilExpiry < 0;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  isExpired ? Colors.red.withValues(alpha: 0.1) : Colors.orange.withValues(alpha: 0.1),
                  isExpired ? Colors.red.withValues(alpha: 0.05) : Colors.orange.withValues(alpha: 0.05),
                ],
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Alert icon
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isExpired ? Colors.red.withValues(alpha: 0.2) : Colors.orange.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isExpired ? Icons.error : Icons.warning,
                      size: 48,
                      color: isExpired ? Colors.red : Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Title
                  Text(
                    isExpired ? 'Membership Expired' : 'Membership Expiring Soon',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isExpired ? Colors.red : Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 12),
                  
                  // Member name
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Details card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isExpired ? Colors.red.withValues(alpha: 0.3) : Colors.orange.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Expiry Date',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              DateFormat('MMM dd, yyyy').format(expiryDate),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isExpired ? Colors.red : Colors.orange,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isExpired ? 'Expired' : 'Expires In',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: 12,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isExpired ? Colors.red.withValues(alpha: 0.2) : Colors.orange.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                isExpired
                                    ? '${(-daysUntilExpiry)} days ago'
                                    : daysUntilExpiry == 0
                                        ? 'Today'
                                        : daysUntilExpiry == 1
                                            ? 'Tomorrow'
                                            : '$daysUntilExpiry days',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isExpired ? Colors.red : Colors.orange,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Action buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _resetScanner();
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(
                              color: isExpired ? Colors.red : Colors.orange,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            'Scan Again',
                            style: TextStyle(
                              color: isExpired ? Colors.red : Colors.orange,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context);
                            setState(() {
                              _showMemberInfo = true;
                              _scannedMember = member;
                              _scannedMemberId = member['id'];
                              _isProcessing = false;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isExpired ? Colors.red : Colors.orange,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: const Text(
                            'Continue',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _resetScanner() {
    setState(() {
      _showMemberInfo = false;
      _scannedMember = null;
      _scannedMemberId = null;
      _isProcessing = false;
      _attendanceMarked = false;
    });
    controller.start();
  }

  Future<void> _markAttendance() async {
    if (_scannedMemberId == null) return;

    try {
      final now = DateTime.now();
      final timeFormat = DateFormat('hh:mm a').format(now);
      
      // Log attendance
      await _firestoreService.logAttendance(_scannedMemberId!, timeFormat);
      
      if (mounted) {
        setState(() {
          _attendanceMarked = true;
        });
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Attendance marked successfully!'),
            duration: Duration(seconds: 2),
          ),
        );
      }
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
        title: const Text('QR Scanner'),
        actions: [
          if (!_showMemberInfo)
            IconButton(
              icon: const Icon(Icons.flash_on),
              onPressed: () => controller.toggleTorch(),
            ),
          if (!_showMemberInfo)
            IconButton(
              icon: const Icon(Icons.cameraswitch),
              onPressed: () => controller.switchCamera(),
            ),
        ],
      ),
      body: _showMemberInfo && _scannedMember != null
          ? _buildMemberInfo()
          : _buildScannerUI(),
    );
  }

  Widget _buildScannerUI() {
    return Column(
      children: [
        Expanded(
          flex: 5,
          child: Stack(
            children: [
              MobileScanner(
                controller: controller,
                onDetect: _handleBarcode,
              ),
              Center(
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary,
                      width: 3,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 1,
          child: Container(
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.qr_code_scanner,
                    size: 40,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Scan Member QR Code',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Position the QR code within the frame',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMemberInfo() {
    final name = _scannedMember?['name'] ?? 'Unknown';
    final phone = _scannedMember?['phone'] ?? 'N/A';
    final email = _scannedMember?['email'] ?? 'N/A';
    final membershipType = _scannedMember?['membershipType'] ?? 'basic';
    final amount = _scannedMember?['amount'] ?? 0;
    final expiryDate = _scannedMember?['expiryDate'] != null
        ? DateTime.parse(_scannedMember!['expiryDate'])
        : DateTime.now();
    
    // Check if membership is expired
    final isExpired = expiryDate.isBefore(DateTime.now());
    final status = isExpired ? 'Expired' : 'Active';
    final statusColor = isExpired ? Colors.red : Colors.green;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Success icon
          Icon(
            Icons.check_circle,
            size: 80,
            color: Colors.green,
          ),
          const SizedBox(height: 16),
          Text(
            'Member Found!',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
          ),
          const SizedBox(height: 24),

          // Member Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: statusColor,
                    child: const Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    membershipType.toUpperCase(),
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Details Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Member Details',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _DetailRow('Phone', phone),
                  _DetailRow('Email', email),
                  _DetailRow('Fee', '₹${amount.toStringAsFixed(2)}'),
                  _DetailRow(
                    'Valid Till',
                    DateFormat('MMM dd, yyyy').format(expiryDate),
                    valueColor: statusColor,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Today's Attendance
          Card(
            color: _attendanceMarked
                ? Colors.green.withValues(alpha: 0.1)
                : Theme.of(context).cardColor,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        _attendanceMarked ? Icons.check_circle : Icons.access_time,
                        color: _attendanceMarked ? Colors.green : Colors.orange,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Today\'s Attendance',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (_attendanceMarked)
                    Text(
                      '✅ Attendance marked at ${DateFormat('hh:mm a').format(DateTime.now())}',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    )
                  else
                    Text(
                      'Click "Mark Attendance" to check in',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 14,
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Action Buttons
          if (!_attendanceMarked)
            ElevatedButton.icon(
              onPressed: _markAttendance,
              icon: const Icon(Icons.check),
              label: const Text('Mark Attendance'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.all(16),
                backgroundColor: Colors.green,
              ),
            ),
          if (!_attendanceMarked) const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MemberDetailsScreen(
                    memberId: _scannedMemberId,
                    memberData: _scannedMember,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.info),
            label: const Text('View Full Details'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _resetScanner,
            icon: const Icon(Icons.qr_code_scanner),
            label: const Text('Scan Another'),
            style: OutlinedButton.styleFrom(
              side: BorderSide(color: Theme.of(context).colorScheme.primary),
              padding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _DetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
