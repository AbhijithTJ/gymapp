import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../utils/role_utils.dart';
import 'member_details_screen.dart';
import 'add_member_screen.dart';

class MemberListScreen extends StatefulWidget {
  const MemberListScreen({super.key});

  @override
  State<MemberListScreen> createState() => _MemberListScreenState();
}

class _MemberListScreenState extends State<MemberListScreen> {
  final _firestoreService = FirestoreService();
  String _searchQuery = '';
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _checkUserRole();
  }

  Future<void> _checkUserRole() async {
    final isAdmin = await RoleUtils.isAdmin();
    setState(() {
      _isAdmin = isAdmin;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: StreamBuilder<List<Map<String, dynamic>>>(
          stream: _firestoreService.getMembersStream(),
          builder: (context, snapshot) {
            final count = snapshot.data?.length ?? 0;
            return Text('Members ($count)');
          },
        ),
        actions: [
          if (_isAdmin)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddMemberScreen()),
                );
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                labelText: 'Search Members',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: _firestoreService.getMembersStream(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (snapshot.hasError) {
                  return Center(
                    child: Text('Error: ${snapshot.error}'),
                  );
                }

                final members = snapshot.data ?? [];
                
                final filteredMembers = members.where((member) {
                  return (member['name'] as String? ?? '')
                      .toLowerCase()
                      .contains(_searchQuery.toLowerCase());
                }).toList();

                if (filteredMembers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 64,
                          color: Colors.grey.withValues(alpha: 0.5),
                        ),
                        const SizedBox(height: 16),
                        const Text('No members found'),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredMembers.length,
                  itemBuilder: (context, index) {
                    final member = filteredMembers[index];
                    final membershipType = member['membershipType'] ?? 'basic';
                    
                    // Check if membership is expired based on expiry date
                    bool isExpired = false;
                    final expiryDate = member['expiryDate'];
                    if (expiryDate != null) {
                      isExpired = DateTime.parse(expiryDate).isBefore(DateTime.now());
                    }
                    
                    final status = isExpired ? 'Expired' : 'Active';
                    final statusColor = isExpired ? Colors.red : Colors.green;
                    final statusIcon = isExpired ? Icons.cancel : Icons.check_circle;
                    
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      color: isExpired ? Colors.red.withValues(alpha: 0.1) : null,
                      child: ListTile(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => MemberDetailsScreen(
                                memberId: member['id'],
                                memberData: member,
                              ),
                            ),
                          );
                        },
                        leading: CircleAvatar(
                          backgroundColor: isExpired ? Colors.red : Theme.of(context).colorScheme.primary,
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                          ),
                        ),
                        title: Text(
                          member['name'] ?? 'Unknown',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isExpired ? Colors.red : null,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  statusIcon,
                                  size: 16,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  status,
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: isExpired ? Colors.red : _getMembershipColor(membershipType),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isExpired ? 'EXPIRED' : membershipType.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Color _getMembershipColor(String type) {
    switch (type.toLowerCase()) {
      case 'premium':
        return Colors.amber;
      case 'vip':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }
}
