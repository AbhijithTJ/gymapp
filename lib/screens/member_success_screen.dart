import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';

class MemberSuccessScreen extends StatelessWidget {
  final Map<String, dynamic> memberData;

  const MemberSuccessScreen({
    super.key,
    required this.memberData,
  });

  Future<void> _shareDetailsWithQR(BuildContext context) async {
    try {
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
      final qrCode = memberData['qrCode'] ?? '';

      // Create a colorful QR code image with text
      final recorder = ui.PictureRecorder();
      final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 600, 800));

      // Background gradient
      final paint = Paint()
        ..shader = ui.Gradient.linear(
          const Offset(0, 0),
          const Offset(600, 800),
          [
            const Color(0xFFFF6B35),
            const Color(0xFFF7931E),
          ],
        );
      canvas.drawRect(const Rect.fromLTWH(0, 0, 600, 800), paint);

      // White container for content
      final whitePaint = Paint()..color = Colors.white;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(20, 30, 560, 740),
          const Radius.circular(20),
        ),
        whitePaint,
      );

      // Header text
      final headerTextPainter = TextPainter(
        text: const TextSpan(
          text: 'GYM MEMBERSHIP',
          style: TextStyle(
            color: Color(0xFFFF6B35),
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      );
      headerTextPainter.layout();
      headerTextPainter.paint(
        canvas,
        Offset(300 - headerTextPainter.width / 2, 50),
      );

      // Member name
      final nameTextPainter = TextPainter(
        text: TextSpan(
          text: name,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      );
      nameTextPainter.layout();
      nameTextPainter.paint(
        canvas,
        Offset(300 - nameTextPainter.width / 2, 100),
      );

      // Details section
      double yOffset = 150;
      final detailsStyle = const TextStyle(
        color: Colors.black87,
        fontSize: 14,
      );
      final labelStyle = const TextStyle(
        color: Color(0xFFFF6B35),
        fontSize: 12,
        fontWeight: FontWeight.bold,
      );

      final details = [
        'Phone: $phone',
        'Type: $membershipType',
        'Fee: ₹${amount.toStringAsFixed(2)}',
        'Valid Till: $expiryDate',
      ];

      for (String detail in details) {
        final textPainter = TextPainter(
          text: TextSpan(text: detail, style: detailsStyle),
          textDirection: ui.TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(canvas, Offset(50, yOffset));
        yOffset += 35;
      }

      // QR Code
      final qrPainter = QrPainter(
        data: qrCode,
        version: QrVersions.auto,
        gapless: false,
        color: const Color(0xFF000000),
        emptyColor: const Color(0xFFFFFFFF),
      );

      final qrImage = await qrPainter.toImageData(200);
      final qrBytes = qrImage!.buffer.asUint8List();
      final qrUiImage = await decodeImageFromList(qrBytes);

      // Draw QR code centered
      canvas.drawImage(
        qrUiImage,
        Offset(300 - 100, yOffset + 20),
        Paint(),
      );

      // Footer text
      final footerTextPainter = TextPainter(
        text: const TextSpan(
          text: 'Thank you for joining Arnold Gym!',
          style: TextStyle(
            color: Color(0xFFFF6B35),
            fontSize: 12,
            fontStyle: FontStyle.italic,
          ),
        ),
        textDirection: ui.TextDirection.ltr,
      );
      footerTextPainter.layout();
      footerTextPainter.paint(
        canvas,
        Offset(300 - footerTextPainter.width / 2, 720),
      );

      final picture = recorder.endRecording();
      final image = await picture.toImage(600, 800);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      final bytes = byteData!.buffer.asUint8List();

      final message = '''
✅ GYM MEMBERSHIP CONFIRMATION

👤 Member: $name
📱 Phone: $phone
🏋️ Type: $membershipType
💰 Fee: ₹${amount.toStringAsFixed(2)}
📅 Valid Till: $expiryDate

Thank you for joining Arnold Gym!
      ''';

      // Share with QR code image
      await Share.shareXFiles(
        [
          XFile.fromData(
            bytes,
            mimeType: 'image/png',
            name: 'arnold_membership_$name.png',
          ),
        ],
        text: message,
        subject: 'Arnold Gym - Membership Confirmation',
      );
    } catch (e) {
      print('Error sharing QR: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error sharing: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM dd, yyyy');
    final name = memberData['name'] ?? 'Unknown';
    final phone = memberData['phone'] ?? 'N/A';
    final membershipType = memberData['membershipType'] ?? 'basic';
    final amount = memberData['amount'] ?? 0;
    final qrCode = memberData['qrCode'] ?? '';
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
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: Colors.black,
                              ),
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons
                  ElevatedButton.icon(
                    onPressed: () => _shareDetailsWithQR(context),
                    icon: const Icon(Icons.share),
                    label: const Text('Share QR Code'),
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
