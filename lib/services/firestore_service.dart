import 'package:cloud_firestore/cloud_firestore.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collections
  static const String usersCollection = 'users';
  static const String membersCollection = 'members';
  static const String loginLogsCollection = 'login_logs';

  // ===== MEMBERS OPERATIONS =====
  
  // Add new member
  Future<String> addMember(Map<String, dynamic> memberData) async {
    try {
      DocumentReference docRef = await _firestore
          .collection(membersCollection)
          .add({
            ...memberData,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          });
      return docRef.id;
    } catch (e) {
      throw 'Error adding member: $e';
    }
  }

  // Get all members
  Future<List<Map<String, dynamic>>> getAllMembers() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(membersCollection)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      throw 'Error fetching members: $e';
    }
  }

  // Get member by ID
  Future<Map<String, dynamic>?> getMemberById(String memberId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(membersCollection)
          .doc(memberId)
          .get();
      
      if (doc.exists) {
        return {'id': doc.id, ...doc.data() as Map<String, dynamic>};
      }
      return null;
    } catch (e) {
      throw 'Error fetching member: $e';
    }
  }

  // Update member
  Future<void> updateMember(String memberId, Map<String, dynamic> data) async {
    try {
      await _firestore
          .collection(membersCollection)
          .doc(memberId)
          .update({
            ...data,
            'updatedAt': FieldValue.serverTimestamp(),
          });
    } catch (e) {
      throw 'Error updating member: $e';
    }
  }

  // Delete member
  Future<void> deleteMember(String memberId) async {
    try {
      await _firestore
          .collection(membersCollection)
          .doc(memberId)
          .delete();
    } catch (e) {
      throw 'Error deleting member: $e';
    }
  }

  // Search members by email
  Future<List<Map<String, dynamic>>> searchMembersByEmail(String email) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(membersCollection)
          .where('email', isEqualTo: email)
          .get();
      
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      throw 'Error searching by email: $e';
    }
  }

  // Search members by phone
  Future<List<Map<String, dynamic>>> searchMembersByPhone(String phone) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(membersCollection)
          .where('phone', isEqualTo: phone)
          .get();
      
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      throw 'Error searching by phone: $e';
    }
  }

  // Check if email already exists
  Future<bool> emailExists(String email) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(membersCollection)
          .where('email', isEqualTo: email)
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw 'Error checking email: $e';
    }
  }

  // Check if phone already exists
  Future<bool> phoneExists(String phone) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(membersCollection)
          .where('phone', isEqualTo: phone)
          .limit(1)
          .get();
      return snapshot.docs.isNotEmpty;
    } catch (e) {
      throw 'Error checking phone: $e';
    }
  }

  // ===== QR CODE OPERATIONS =====
  
  // Log QR scan
  Future<void> logQRScan(String memberId, String scannedBy) async {
    try {
      await _firestore.collection('qr_scans').add({
        'memberId': memberId,
        'scannedBy': scannedBy,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Error logging QR scan: $e';
    }
  }

  // Get member by QR code
  Future<Map<String, dynamic>?> getMemberByQRCode(String qrCode) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(membersCollection)
          .where('qrCode', isEqualTo: qrCode)
          .limit(1)
          .get();
      
      if (snapshot.docs.isNotEmpty) {
        var doc = snapshot.docs.first;
        return {'id': doc.id, ...doc.data() as Map<String, dynamic>};
      }
      return null;
    } catch (e) {
      throw 'Error fetching member by QR: $e';
    }
  }

  // ===== ATTENDANCE OPERATIONS =====
  
  // Log attendance
  Future<void> logAttendance(String memberId, String checkInTime) async {
    try {
      await _firestore.collection('attendance').add({
        'memberId': memberId,
        'checkInTime': checkInTime,
        'date': DateTime.now().toIso8601String().split('T')[0],
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      throw 'Error logging attendance: $e';
    }
  }

  // Get attendance records
  Future<List<Map<String, dynamic>>> getAttendanceRecords(String memberId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('attendance')
          .where('memberId', isEqualTo: memberId)
          .orderBy('timestamp', descending: true)
          .get();
      
      return snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
    } catch (e) {
      throw 'Error fetching attendance: $e';
    }
  }

  // ===== REAL-TIME LISTENERS =====
  
  // Stream of all members
  Stream<List<Map<String, dynamic>>> getMembersStream() {
    return _firestore
        .collection(membersCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
            .toList());
  }

  // Stream of single member
  Stream<Map<String, dynamic>?> getMemberStream(String memberId) {
    return _firestore
        .collection(membersCollection)
        .doc(memberId)
        .snapshots()
        .map((doc) {
          if (doc.exists) {
            return {'id': doc.id, ...doc.data() as Map<String, dynamic>};
          }
          return null;
        });
  }

  // Get today's attendance records
  Future<List<Map<String, dynamic>>> getTodayAttendance() async {
    try {
      final today = DateTime.now().toIso8601String().split('T')[0];
      
      QuerySnapshot snapshot = await _firestore
          .collection('attendance')
          .where('date', isEqualTo: today)
          .get();
      
      final docs = snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();
      
      // Sort by timestamp in memory
      docs.sort((a, b) {
        final timestampA = a['timestamp'] as Timestamp?;
        final timestampB = b['timestamp'] as Timestamp?;
        if (timestampA == null || timestampB == null) return 0;
        return timestampB.compareTo(timestampA);
      });
      
      return docs;
    } catch (e) {
      throw 'Error fetching today\'s attendance: $e';
    }
  }

  // Stream of today's attendance
  Stream<List<Map<String, dynamic>>> getTodayAttendanceStream() {
    final today = DateTime.now().toIso8601String().split('T')[0];
    
    return _firestore
        .collection('attendance')
        .where('date', isEqualTo: today)
        .snapshots()
        .map((snapshot) {
          final docs = snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
              .toList();
          
          // Sort by timestamp in memory
          docs.sort((a, b) {
            final timestampA = a['timestamp'] as Timestamp?;
            final timestampB = b['timestamp'] as Timestamp?;
            if (timestampA == null || timestampB == null) return 0;
            return timestampB.compareTo(timestampA);
          });
          
          return docs;
        });
  }

  // Get member name by ID
  Future<String> getMemberName(String memberId) async {
    try {
      DocumentSnapshot doc = await _firestore
          .collection(membersCollection)
          .doc(memberId)
          .get();
      
      if (doc.exists) {
        return doc['name'] ?? 'Unknown';
      }
      return 'Unknown';
    } catch (e) {
      return 'Unknown';
    }
  }

  // Get total members count
  Future<int> getTotalMembersCount() async {
    try {
      AggregateQuerySnapshot snapshot = await _firestore
          .collection(membersCollection)
          .count()
          .get();
      return snapshot.count ?? 0;
    } catch (e) {
      throw 'Error getting members count: $e';
    }
  }

  // Get active members count (not expired)
  Future<int> getActiveMembersCount() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(membersCollection)
          .get();
      
      final activeCount = snapshot.docs.where((doc) {
        final expiryDate = doc['expiryDate'];
        if (expiryDate == null) return false;
        return DateTime.parse(expiryDate).isAfter(DateTime.now());
      }).length;
      
      return activeCount;
    } catch (e) {
      throw 'Error getting active members count: $e';
    }
  }

  // Get expired members count
  Future<int> getExpiredMembersCount() async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(membersCollection)
          .get();
      
      final expiredCount = snapshot.docs.where((doc) {
        final expiryDate = doc['expiryDate'];
        if (expiryDate == null) return false;
        return DateTime.parse(expiryDate).isBefore(DateTime.now());
      }).length;
      
      return expiredCount;
    } catch (e) {
      throw 'Error getting expired members count: $e';
    }
  }

  // ===== PAYMENT OPERATIONS =====

  // Add payment record
  Future<String> addPayment(Map<String, dynamic> paymentData) async {
    try {
      DocumentReference docRef = await _firestore
          .collection('payments')
          .add({
            ...paymentData,
            'createdAt': FieldValue.serverTimestamp(),
          });
      return docRef.id;
    } catch (e) {
      throw 'Error adding payment: $e';
    }
  }

  // Get payment history for a member
  Future<List<Map<String, dynamic>>> getPaymentHistory(String memberId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('payments')
          .where('memberId', isEqualTo: memberId)
          .get();

      final docs = snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
          .toList();

      // Sort by paymentDate in memory
      docs.sort((a, b) {
        final dateA = DateTime.parse(a['paymentDate'] ?? DateTime.now().toIso8601String());
        final dateB = DateTime.parse(b['paymentDate'] ?? DateTime.now().toIso8601String());
        return dateB.compareTo(dateA);
      });

      return docs;
    } catch (e) {
      throw 'Error fetching payment history: $e';
    }
  }

  // Get payment history stream
  Stream<List<Map<String, dynamic>>> getPaymentHistoryStream(String memberId) {
    return _firestore
        .collection('payments')
        .where('memberId', isEqualTo: memberId)
        .snapshots()
        .map((snapshot) {
          final docs = snapshot.docs
              .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
              .toList();

          // Sort by paymentDate in memory
          docs.sort((a, b) {
            final dateA = DateTime.parse(a['paymentDate'] ?? DateTime.now().toIso8601String());
            final dateB = DateTime.parse(b['paymentDate'] ?? DateTime.now().toIso8601String());
            return dateB.compareTo(dateA);
          });

          return docs;
        });
  }
}
