import 'package:flutter/material.dart';
import '../../../../../../core/utils/responsive.dart';

class WithdrawDialog extends StatefulWidget {
  final Function(double amount, Map<String, String> accountDetails) onWithdraw;

  const WithdrawDialog({super.key, required this.onWithdraw});

  @override
  State<WithdrawDialog> createState() => _WithdrawDialogState();
}

class _WithdrawDialogState extends State<WithdrawDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _accountNumberController = TextEditingController();
  final _accountNameController = TextEditingController();
  final _bankController = TextEditingController();
  String _selectedMethod = 'bank';

  @override
  void dispose() {
    _amountController.dispose();
    _accountNumberController.dispose();
    _accountNameController.dispose();
    _bankController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Withdraw Funds'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '₦',
                  hintText: '0.00',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter an amount';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Please enter a valid amount';
                  }
                  if (amount < 100) {
                    return 'Minimum withdrawal is ₦100';
                  }
                  return null;
                },
              ),
              Responsive.spacing(height: 16),
              const Text('Withdrawal Method'),
              Responsive.spacing(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedMethod,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'bank', child: Text('Bank Account')),
                  DropdownMenuItem(value: 'momo', child: Text('Mobile Money')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedMethod = value);
                  }
                },
              ),
              Responsive.spacing(height: 16),
              if (_selectedMethod == 'bank') ...[
                TextFormField(
                  controller: _accountNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Account Number',
                    hintText: '1234567890',
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter account number';
                    }
                    if (value.length < 10) {
                      return 'Invalid account number';
                    }
                    return null;
                  },
                ),
                Responsive.spacing(height: 16),
                TextFormField(
                  controller: _accountNameController,
                  decoration: const InputDecoration(
                    labelText: 'Account Name',
                    hintText: 'John Doe',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter account name';
                    }
                    return null;
                  },
                ),
                Responsive.spacing(height: 16),
                TextFormField(
                  controller: _bankController,
                  decoration: const InputDecoration(
                    labelText: 'Bank Name',
                    hintText: 'Access Bank',
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter bank name';
                    }
                    return null;
                  },
                ),
              ] else ...[
                TextFormField(
                  controller: _accountNumberController,
                  decoration: const InputDecoration(
                    labelText: 'Mobile Money Number',
                    hintText: '08012345678',
                  ),
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter mobile money number';
                    }
                    if (value.length < 10) {
                      return 'Invalid phone number';
                    }
                    return null;
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final amount = double.parse(_amountController.text);
              final accountDetails = <String, String>{
                'method': _selectedMethod,
              };
              if (_selectedMethod == 'bank') {
                accountDetails['accountNumber'] = _accountNumberController.text;
                accountDetails['accountName'] = _accountNameController.text;
                accountDetails['bank'] = _bankController.text;
              } else {
                accountDetails['phoneNumber'] = _accountNumberController.text;
              }
              widget.onWithdraw(amount, accountDetails);
            }
          },
          child: const Text('Withdraw'),
        ),
      ],
    );
  }
}
