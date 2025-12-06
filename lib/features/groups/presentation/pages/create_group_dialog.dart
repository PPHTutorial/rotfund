import 'package:flutter/material.dart';
import '../../../../../../core/utils/responsive.dart';

class CreateGroupDialog extends StatefulWidget {
  final Function(
    String name,
    String description,
    String cycleType,
    double amount,
    int cycleLength,
  )
  onCreate;

  const CreateGroupDialog({super.key, required this.onCreate});

  @override
  State<CreateGroupDialog> createState() => _CreateGroupDialogState();
}

class _CreateGroupDialogState extends State<CreateGroupDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _cycleLengthController = TextEditingController();
  String _selectedCycleType = 'monthly';

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _amountController.dispose();
    _cycleLengthController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      insetPadding: Responsive.margin(all: 24),
      contentPadding: Responsive.padding(all: 16),
      title: const Text('Create New Group'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Group Name *',
                  hintText: 'My Savings Group',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a group name';
                  }
                  if (value.length < 3) {
                    return 'Group name must be at least 3 characters';
                  }
                  return null;
                },
              ),
              Responsive.spacing(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Optional description',
                ),
                maxLines: 3,
              ),
              Responsive.spacing(height: 16),
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(
                  labelText: 'Contribution Amount *',
                  prefixText: '₦',
                  hintText: '0.00',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter contribution amount';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'Please enter a valid amount';
                  }
                  if (amount < 100) {
                    return 'Minimum contribution is ₦100';
                  }
                  return null;
                },
              ),
              Responsive.spacing(height: 16),
              const Text('Cycle Type *'),
              Responsive.spacing(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCycleType,
                decoration: const InputDecoration(border: OutlineInputBorder()),
                items: const [
                  DropdownMenuItem(value: 'weekly', child: Text('Weekly')),
                  DropdownMenuItem(value: 'biweekly', child: Text('Bi-weekly')),
                  DropdownMenuItem(value: 'monthly', child: Text('Monthly')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCycleType = value);
                  }
                },
              ),
              Responsive.spacing(height: 16),
              TextFormField(
                controller: _cycleLengthController,
                decoration: const InputDecoration(
                  labelText: 'Number of Cycles *',
                  hintText: '12',
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter number of cycles';
                  }
                  final cycles = int.tryParse(value);
                  if (cycles == null || cycles <= 0) {
                    return 'Please enter a valid number';
                  }
                  if (cycles < 2) {
                    return 'Minimum cycles is 2';
                  }
                  return null;
                },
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
            if (_formKey.currentState!.validate()) {
              final amount = double.parse(_amountController.text);
              final cycleLength = int.parse(_cycleLengthController.text);
              widget.onCreate(
                _nameController.text,
                _descriptionController.text,
                _selectedCycleType,
                amount,
                cycleLength,
              );
            }
          },
          child: const Text('Create'),
        ),
      ],
    );
  }
}
