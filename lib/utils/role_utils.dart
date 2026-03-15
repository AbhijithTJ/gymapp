import '../services/session_service.dart';

class RoleUtils {
  static const String roleAdmin = 'admin';
  static const String roleStaff = 'staff';

  // Check if user is admin
  static Future<bool> isAdmin() async {
    final sessionService = SessionService();
    return await sessionService.isAdmin();
  }

  // Check if user is staff
  static Future<bool> isStaff() async {
    final sessionService = SessionService();
    final role = await sessionService.getUserRole();
    return role == roleStaff;
  }

  // Get user role
  static Future<String> getUserRole() async {
    final sessionService = SessionService();
    return await sessionService.getUserRole();
  }

  // Check if user can edit members
  static Future<bool> canEditMembers() async {
    return await isAdmin();
  }

  // Check if user can delete members
  static Future<bool> canDeleteMembers() async {
    return await isAdmin();
  }

  // Check if user can view payments
  static Future<bool> canViewPayments() async {
    return await isAdmin();
  }

  // Check if user can view cash ledger
  static Future<bool> canViewCashLedger() async {
    return await isAdmin();
  }
}
