import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:go_router/go_router.dart';
import '../../../domain/entities/transaction.dart';
import '../../../domain/entities/account.dart';
import '../../providers/auth_provider.dart';
import '../../providers/transaction_provider.dart';
import '../../providers/account_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';

class AddTransactionScreen extends ConsumerStatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  ConsumerState<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends ConsumerState<AddTransactionScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController(text: '0');
  final _titleController = TextEditingController();
  final _notesController = TextEditingController();
  
  TransactionCategory _selectedCategory = TransactionCategory.other;
  String? _selectedAccountId;
  String? _selectedTargetAccountId; // For transfers
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _amountController.dispose();
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _onKeypadTap(String value) {
    setState(() {
      if (value == 'C') {
        _amountController.text = '0';
      } else if (value == '⌫') {
        if (_amountController.text.length > 1) {
          _amountController.text = _amountController.text.substring(0, _amountController.text.length - 1);
        } else {
          _amountController.text = '0';
        }
      } else {
        if (_amountController.text == '0') {
          _amountController.text = value;
        } else {
          _amountController.text += value;
        }
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  TransactionType get _currentTransactionType {
    switch (_tabController.index) {
      case 0:
        return TransactionType.expense;
      case 1:
        return TransactionType.income;
      case 2:
        return TransactionType.transfer;
      default:
        return TransactionType.expense;
    }
  }

  Future<void> _submitTransaction() async {
    if (!_formKey.currentState!.validate()) return;
    
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid amount greater than 0')),
      );
      return;
    }

    if (_selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an account')),
      );
      return;
    }

    if (_currentTransactionType == TransactionType.transfer && _selectedTargetAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a target account for transfer')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final user = await ref.read(authStateProvider.future);
    if (user == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not authenticated')),
        );
      }
      setState(() => _isLoading = false);
      return;
    }

    final transaction = Transaction(
      id: const Uuid().v4(),
      userId: user.id,
      accountId: _selectedAccountId!,
      targetAccountId: _currentTransactionType == TransactionType.transfer ? _selectedTargetAccountId : null,
      amount: amount,
      type: _currentTransactionType,
      category: _currentTransactionType == TransactionType.transfer ? TransactionCategory.other : _selectedCategory,
      title: _titleController.text.trim(),
      notes: _notesController.text.trim(),
      date: _selectedDate,
      createdAt: DateTime.now(),
    );

    try {
      await ref.read(transactionListProvider(user.id).notifier).addTransaction(transaction);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Transaction added successfully!')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add transaction: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildNumericKeypad() {
    final keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['C', '0', '⌫'],
    ];

    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.all(16),
      child: Column(
        children: keys.map((row) {
          return Expanded(
            child: Row(
              children: row.map((key) {
                return Expanded(
                  child: InkWell(
                    onTap: () => _onKeypadTap(key),
                    borderRadius: BorderRadius.circular(16),
                    child: Center(
                      child: Text(
                        key,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: key == 'C' || key == '⌫' ? FontWeight.w500 : FontWeight.w600,
                          color: key == 'C' ? Theme.of(context).colorScheme.error : null,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userAsync = ref.watch(authStateProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Transaction'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: theme.colorScheme.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: theme.colorScheme.primary,
          tabs: const [
            Tab(text: 'Expense'),
            Tab(text: 'Income'),
            Tab(text: 'Transfer'),
          ],
          onTap: (index) {
            setState(() {
              // Trigger rebuild to update category options and fields
            });
          },
        ),
      ),
      body: userAsync.when(
        data: (user) {
          if (user == null) return const Center(child: Text('Not authenticated'));
          
          final accountsAsync = ref.watch(watchAccountsProvider(user.id));
          
          return accountsAsync.when(
            data: (accounts) {
              if (accounts.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('You need an account first to add transactions.'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context.push('/add-account'),
                        child: const Text('Add Account'),
                      ),
                    ],
                  ),
                );
              }
              
              if (_selectedAccountId == null) {
                _selectedAccountId = accounts.first.id;
              }

              return Form(
                key: _formKey,
                child: Column(
                  children: [
                    Expanded(
                      flex: 6,
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Amount Display
                            Center(
                              child: Text(
                                'Rp ${_amountController.text.replaceAllMapped(RegExp(r"\\B(?=(\\d{3})+(?!\\d))"), (match) => ",")}',
                                style: TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: _currentTransactionType == TransactionType.expense 
                                      ? theme.colorScheme.error 
                                      : (_currentTransactionType == TransactionType.income 
                                          ? theme.colorScheme.secondary 
                                          : theme.colorScheme.primary),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                            
                            // Account Selector
                            DropdownButtonFormField<String>(
                              value: _selectedAccountId,
                              decoration: InputDecoration(
                                labelText: _currentTransactionType == TransactionType.transfer ? 'From Account' : 'Account',
                                prefixIcon: const Icon(Icons.account_balance_wallet),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                              items: accounts.map((acc) {
                                return DropdownMenuItem(
                                  value: acc.id,
                                  child: Text('${acc.name} (${acc.balance})'),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() => _selectedAccountId = val);
                              },
                            ),
                            const SizedBox(height: 16),
                            
                            // Target Account for Transfer
                            if (_currentTransactionType == TransactionType.transfer) ...[
                              DropdownButtonFormField<String>(
                                value: _selectedTargetAccountId,
                                decoration: InputDecoration(
                                  labelText: 'To Account',
                                  prefixIcon: const Icon(Icons.account_balance),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                items: accounts.map((acc) {
                                  return DropdownMenuItem(
                                    value: acc.id,
                                    child: Text('${acc.name} (${acc.balance})'),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  setState(() => _selectedTargetAccountId = val);
                                },
                                validator: (val) {
                                  if (val == null) return 'Please select a target account';
                                  if (val == _selectedAccountId) return 'Source and target must be different';
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                            ],

                            // Category Selector (Not for transfer)
                            if (_currentTransactionType != TransactionType.transfer) ...[
                              DropdownButtonFormField<TransactionCategory>(
                                value: _selectedCategory,
                                decoration: InputDecoration(
                                  labelText: 'Category',
                                  prefixIcon: const Icon(Icons.category),
                                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                items: TransactionCategory.values.map((cat) {
                                  return DropdownMenuItem(
                                    value: cat,
                                    child: Text(cat.name[0].toUpperCase() + cat.name.substring(1)),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) setState(() => _selectedCategory = val);
                                },
                              ),
                              const SizedBox(height: 16),
                            ],

                            CustomTextField(
                              controller: _titleController,
                              label: 'Title',
                              hint: 'What was this for?',
                              prefixIcon: const Icon(Icons.title),
                              validator: (val) => val == null || val.isEmpty ? 'Title is required' : null,
                            ),
                            const SizedBox(height: 16),
                            
                            CustomTextField(
                              controller: _notesController,
                              label: 'Notes (Optional)',
                              hint: 'Any details?',
                              prefixIcon: const Icon(Icons.notes),
                            ),
                            const SizedBox(height: 16),
                            
                            ListTile(
                              title: const Text('Date'),
                              subtitle: Text('${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
                              leading: const Icon(Icons.calendar_today),
                              onTap: () => _selectDate(context),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: Colors.grey.shade300),
                              ),
                            ),
                            const SizedBox(height: 24),
                            
                            CustomButton(
                              text: 'Save Transaction',
                              onPressed: _submitTransaction,
                              isLoading: _isLoading,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: _buildNumericKeypad(),
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Center(child: Text('Error: $err')),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }
}
