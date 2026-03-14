import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../services/firestore_service.dart';
import 'member_success_screen.dart';

class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();
  
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _amountController = TextEditingController();
  
  String _selectedMembershipType = 'basic';
  DateTime? _joinDate;
  DateTime? _expiryDate;
  bool _isLoading = false;
  String? _errorMessage;
  
  // Real-time validation states
  bool _emailChecking = false;
  String? _emailError;
  bool _emailValid = false;
  
  bool _phoneChecking = false;
  String? _phoneError;
  bool _phoneValid = false;

  // Payment method
  String _selectedPaymentMethod = 'cash';
  final _transactionIdController = TextEditingController();

  final List<String> membershipTypes = ['basic', 'premium', 'vip'];

  @override
  void initState() {
    super.initState();
    // Add listeners for real-time validation
    _emailController.addListener(_validateEmailRealtime);
    _phoneController.addListener(_validatePhoneRealtime);
    // Set default dates
    _joinDate = DateTime.now();
    _expiryDate = DateTime.now().add(const Duration(days: 30));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _amountController.dispose();
    _transactionIdController.dispose();
    super.dispose();
  }

  // Real-time email validation
  Future<void> _validateEmailRealtime() async {
    final email = _emailController.text.trim();
    
    if (email.isEmpty) {
      setState(() {
        _emailError = null;
        _emailValid = false;
        _emailChecking = false;
      });
      return;
    }

    // Check email format first
    if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(email)) {
      setState(() {
        _emailError = 'Invalid email format';
        _emailValid = false;
        _emailChecking = false;
      });
      return;
    }

    setState(() {
      _emailChecking = true;
    });

    try {
      bool exists = await _firestoreService.emailExists(email);
      if (mounted) {
        setState(() {
          if (exists) {
            _emailError = 'This email is already registered!';
            _emailValid = false;
          } else {
            _emailError = null;
            _emailValid = true;
          }
          _emailChecking = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _emailError = 'Error checking email';
          _emailValid = false;
          _emailChecking = false;
        });
      }
    }
  }

  // Real-time phone validation
  Future<void> _validatePhoneRealtime() async {
    final phone = _phoneController.text.trim();
    
    if (phone.isEmpty) {
      setState(() {
        _phoneError = null;
        _phoneValid = false;
        _phoneChecking = false;
      });
      return;
    }

    if (phone.length < 10) {
      setState(() {
        _phoneError = 'Phone must be at least 10 digits';
        _phoneValid = false;
        _phoneChecking = false;
      });
      return;
    }

    setState(() {
      _phoneChecking = true;
    });

    try {
      bool exists = await _firestoreService.phoneExists(phone);
      if (mounted) {
        setState(() {
          if (exists) {
            _phoneError = 'This phone is already registered!';
            _phoneValid = false;
          } else {
            _phoneError = null;
            _phoneValid = true;
          }
          _phoneChecking = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _phoneError = 'Error checking phone';
          _phoneValid = false;
          _phoneChecking = false;
        });
      }
    }
  }

  Future<void> _selectDate(BuildContext context, bool isJoinDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    
    if (picked != null) {
      setState(() {
        if (isJoinDate) {
          _joinDate = picked;
        } else {
          _expiryDate = picked;
        }
      });
    }
  }

  Future<void> _addMember() async {
    if (!_formKey.currentState!.validate()) return;
    
    // Check real-time validations
    if (!_emailValid) {
      setState(() {
        _errorMessage = 'Please enter a valid and unique email';
      });
      return;
    }

    if (!_phoneValid) {
      setState(() {
        _errorMessage = 'Please enter a valid and unique phone number';
      });
      return;
    }

    if (_joinDate == null || _expiryDate == null) {
      setState(() {
        _errorMessage = 'Please select both join and expiry dates';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Generate unique QR code
      const uuid = Uuid();
      String qrCode = uuid.v4();

      Map<String, dynamic> memberData = {
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'address': _addressController.text.trim(),
        'amount': double.parse(_amountController.text.trim()),
        'qrCode': qrCode,
        'membershipType': _selectedMembershipType,
        'joinDate': _joinDate!.toIso8601String(),
        'expiryDate': _expiryDate!.toIso8601String(),
        'status': 'active',
      };

      String memberId = await _firestoreService.addMember(memberData);

      // Record initial payment
      Map<String, dynamic> paymentData = {
        'memberId': memberId,
        'amount': double.parse(_amountController.text.trim()),
        'paymentMethod': _selectedPaymentMethod,
        'transactionId': _selectedPaymentMethod == 'google_pay'
            ? _transactionIdController.text.trim()
            : null,
        'paymentDate': DateTime.now().toIso8601String(),
        'type': 'initial',
        'expiryDate': _expiryDate!.toIso8601String(),
      };
      await _firestoreService.addPayment(paymentData);

      if (mounted) {
        // Navigate to success screen
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => MemberSuccessScreen(
              memberData: {
                ...memberData,
                'id': memberId,
              },
            ),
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
        title: const Text('Add New Member'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
              // Personal Information Section
              Text(
                'Personal Information',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nameController,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter member name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                enabled: !_isLoading,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  helperText: 'Must be unique',
                  suffixIcon: _emailChecking
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : _emailValid
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : null,
                  errorText: _emailError,
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                enabled: !_isLoading,
                decoration: InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  helperText: 'Must be unique',
                  suffixIcon: _phoneChecking
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: Padding(
                            padding: EdgeInsets.all(8.0),
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        )
                      : _phoneValid
                          ? const Icon(Icons.check_circle, color: Colors.green)
                          : null,
                  errorText: _phoneError,
                ),
                keyboardType: TextInputType.phone,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _addressController,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  labelText: 'Address',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                maxLines: 2,
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter address';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // Membership Information Section
              Text(
                'Membership Information',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedMembershipType,
                decoration: const InputDecoration(
                  labelText: 'Membership Type',
                  prefixIcon: Icon(Icons.card_membership),
                ),
                items: membershipTypes.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type.toUpperCase()),
                  );
                }).toList(),
                onChanged: _isLoading ? null : (value) {
                  if (value != null) {
                    setState(() {
                      _selectedMembershipType = value;
                    });
                  }
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _amountController,
                enabled: !_isLoading,
                decoration: const InputDecoration(
                  labelText: 'Membership Amount',
                  prefixIcon: Icon(Icons.attach_money),
                  hintText: '0.00',
                ),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Please enter amount';
                  }
                  if (double.tryParse(value!) == null) {
                    return 'Please enter a valid amount';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              // Payment Method Section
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
              const SizedBox(height: 16),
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
              // Dates Section
              Text(
                'Membership Dates',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              GestureDetector(
                onTap: _isLoading ? null : () => _selectDate(context, true),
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
                              'Join Date',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              _joinDate != null
                                  ? '${_joinDate!.day}/${_joinDate!.month}/${_joinDate!.year}'
                                  : 'Select date',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _isLoading ? null : () => _selectDate(context, false),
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
                              'Expiry Date (Default: 1 Month)',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            Text(
                              _expiryDate != null
                                  ? '${_expiryDate!.day}/${_expiryDate!.month}/${_expiryDate!.year}'
                                  : 'Select date',
                              style: const TextStyle(fontSize: 16),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: (_isLoading || !_emailValid || !_phoneValid) ? null : _addMember,
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Add Member',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
