import 'package:flutter/material.dart';
import '../../../../../../core/utils/responsive.dart';

class RequestLoanDialog extends StatefulWidget {
  final Function(String groupId, String cycleId, double amount) onRequest;

  const RequestLoanDialog({super.key, required this.onRequest});

  @override
  State<RequestLoanDialog> createState() => _RequestLoanDialogState();
}

class _RequestLoanDialogState extends State<RequestLoanDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String? _selectedGroupId;
  String? _selectedCycleId;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Request Emergency Loan'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Select Group'),
              Responsive.spacing(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedGroupId,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Select a group',
                ),
                items: const [
                  // TODO: Load from groups provider
                  DropdownMenuItem(value: 'group1', child: Text('Group 1')),
                  DropdownMenuItem(value: 'group2', child: Text('Group 2')),
                ],
                onChanged: (value) {
                  setState(() {
                    _selectedGroupId = value;
                    _selectedCycleId = null; // Reset cycle when group changes
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please select a group';
                  }
                  return null;
                },
              ),
              Responsive.spacing(height: 16),
              if (_selectedGroupId != null) ...[
                const Text('Select Cycle'),
                Responsive.spacing(height: 8),
                DropdownButtonFormField<String>(
                  value: _selectedCycleId,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'Select a cycle',
                  ),
                  items: const [
                    // TODO: Load cycles for selected group
                    DropdownMenuItem(value: 'cycle1', child: Text('Cycle 1')),
                    DropdownMenuItem(value: 'cycle2', child: Text('Cycle 2')),
                  ],
                  onChanged: (value) {
                    setState(() => _selectedCycleId = value);
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a cycle';
                    }
                    return null;
                  },
                ),
                Responsive.spacing(height: 16),
              ],
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Loan Amount *',
                  prefixText: '₦',
                  hintText: '0.00',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter loan amount';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Please enter a valid amount';
                  }
                  if (amount < 100) {
                    return 'Minimum loan is ₦100';
                  }
                  return null;
                },
              ),
              Responsive.spacing(height: 16),
              Container(
                padding: Responsive.padding(all: 12),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      size: Responsive.fontSize(20),
                      color: Colors.blue,
                    ),
                    Responsive.spacing(width: 8),
                    Expanded(
                      child: Text(
                        'Loan approval depends on your trust score and group eligibility',
                        style: TextStyle(
                          fontSize: Responsive.fontSize(12),
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
            if (_formKey.currentState!.validate() &&
                _selectedGroupId != null &&
                _selectedCycleId != null) {
              final amount = double.parse(_amountController.text);
              widget.onRequest(_selectedGroupId!, _selectedCycleId!, amount);
            }
          },
          child: const Text('Request Loan'),
        ),
      ],
    );
  }
}
