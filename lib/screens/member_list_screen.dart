import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../services/call_service.dart';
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
  final _callService = CallService();
  String _searchQuery = '';
  bool _isAdmin = false;
  bool _isSelectionMode = false;
  Set<String> _selectedMemberIds = {};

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

  void _toggleMemberSelection(String memberId) {
    setState(() {
      if (_selectedMemberIds.contains(memberId)) {
        _selectedMemberIds.remove(memberId);
      } else {
        _selectedMemberIds.add(memberId);
      }
    });
  }

  void _enterSelectionMode() {
    setState(() {
      _isSelectionMode = true;
    });
  }

  void _exitSelectionMode() {
    setState(() {
      _isSelectionMode = false;
      _selectedMemberIds.clear();
    });
  }

  Future<void> _deleteSelectedMembers() async {
    if (_selectedMemberIds.isEmpty) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Members'),
          content: Text(
            'Are you sure you want to delete ${_selectedMemberIds.length} member(s)? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.pop(context);
                await _performBulkDelete();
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

  Future<void> _performBulkDelete() async {
    try {
      int deletedCount = 0;
      for (String memberId in _selectedMemberIds) {
        try {
          await _firestoreService.deleteMember(memberId);
          deletedCount++;
        } catch (e) {
          print('Error deleting member $memberId: $e');
        }
      }

      if (mounted) {
        _exitSelectionMode();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$deletedCount member(s) deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting members: $e')),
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
    return Scaffold(
      appBar: AppBar(
        title: _isSelectionMode
            ? Text('${_selectedMemberIds.length} selected')
            : StreamBuilder<List<Map<String, dynamic>>>(
                stream: _firestoreService.getMembersStream(),
                builder: (context, snapshot) {
                  final count = snapshot.data?.length ?? 0;
                  return Text('Members ($count)');
                },
              ),
        actions: [
          if (_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _selectedMemberIds.isEmpty
                  ? null
                  : _deleteSelectedMembers,
            ),
          if (_isSelectionMode)
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: _exitSelectionMode,
            ),
          if (!_isSelectionMode && _isAdmin)
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AddMemberScreen()),
                );
              },
            ),
          if (!_isSelectionMode && _isAdmin)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: _enterSelectionMode,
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
                  key: ValueKey('member_list_${filteredMembers.length}'),
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: filteredMembers.length,
                  itemBuilder: (context, index) {
                    final member = filteredMembers[index];
                    final memberId = member['id'] as String;
                    final membershipType = member['membershipType'] ?? 'basic';
                    final isSelected = _selectedMemberIds.contains(memberId);
                    
                    // Check if membership is expired based on expiry date
                    bool isExpired = false;
                    final expiryDate = member['expiryDate'];
                    if (expiryDate != null) {
                      isExpired = DateTime.parse(expiryDate).isBefore(DateTime.now());
                    }
                    
                    final status = isExpired ? 'Expired' : 'Active';
                    final statusColor = isExpired ? Colors.red : Colors.green;
                    final statusIcon = isExpired ? Icons.cancel : Icons.check_circle;
                    
                    return RepaintBoundary(
                      child: Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: isSelected
                            ? Theme.of(context).colorScheme.primary.withValues(alpha: 0.2)
                            : (isExpired ? Colors.red.withValues(alpha: 0.1) : null),
                        child: ListTile(
                          onTap: () {
                            if (_isSelectionMode) {
                              _toggleMemberSelection(memberId);
                            } else {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => MemberDetailsScreen(
                                    memberId: memberId,
                                    memberData: member,
                                  ),
                                ),
                              );
                            }
                          },
                          onLongPress: _isAdmin && !_isSelectionMode
                              ? () {
                                  _enterSelectionMode();
                                  _toggleMemberSelection(memberId);
                                }
                              : null,
                          leading: _isSelectionMode && _isAdmin
                              ? Checkbox(
                                  value: isSelected,
                                  onChanged: (_) {
                                    _toggleMemberSelection(memberId);
                                  },
                                )
                              : CircleAvatar(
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
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.call, color: Colors.green),
                                onPressed: () {
                                  final phone = member['phone'] as String? ?? '';
                                  if (phone.isNotEmpty) {
                                    _makeCall(phone, member['name'] ?? 'Member');
                                  } else {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('No phone number available')),
                                    );
                                  }
                                },
                              ),
                              Container(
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
                            ],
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
