import 'package:flutter/material.dart';
import '../models/service.dart';
import '../database/database_helper.dart';

class AddEditServiceScreen extends StatefulWidget {
  final Service? service;
  final VoidCallback onSave;

  AddEditServiceScreen({this.service, required this.onSave});

  @override
  _AddEditServiceScreenState createState() => _AddEditServiceScreenState();
}

class _AddEditServiceScreenState extends State<AddEditServiceScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _categoryController;
  late TextEditingController _amountController;
  late TextEditingController _referenceController;
  late TextEditingController _portalController;
  DateTime _dueDate = DateTime.now();
  bool _isPaid = false;
  String _paymentType = 'one-time';
  String? _frequency;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.service?.name ?? '');
    _categoryController = TextEditingController(text: widget.service?.category ?? '');
    _amountController = TextEditingController(text: widget.service?.amount.toString() ?? '');
    _referenceController = TextEditingController(text: widget.service?.reference ?? '');
    _portalController = TextEditingController(text: widget.service?.paymentPortalUrl ?? '');
    _dueDate = widget.service?.dueDate ?? DateTime.now();
    _isPaid = widget.service?.isPaid ?? false;
    _paymentType = widget.service?.paymentType ?? 'one-time';
    _frequency = widget.service?.frequency;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _amountController.dispose();
    _referenceController.dispose();
    _portalController.dispose();
    super.dispose();
  }

  void _saveService() async {
    if (_formKey.currentState!.validate()) {
      Service service = Service(
        id: widget.service?.id,
        name: _nameController.text,
        category: _categoryController.text,
        dueDate: _dueDate,
        amount: double.parse(_amountController.text),
        reference: _referenceController.text.isEmpty ? null : _referenceController.text,
        paymentPortalUrl: _portalController.text.isEmpty ? null : _portalController.text,
        receiptUrl: widget.service?.receiptUrl,
        isPaid: _isPaid,
        paymentType: _paymentType,
        frequency: _paymentType == 'recurring' ? _frequency : null,
      );
      if (widget.service == null) {
        await DatabaseHelper().insertService(service);
      } else {
        await DatabaseHelper().updateService(service);
      }
      widget.onSave();
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.service == null ? 'Add Service' : 'Edit Service'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: 'Name'),
                validator: (value) => value!.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _categoryController,
                decoration: InputDecoration(labelText: 'Category'),
                validator: (value) => value!.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _referenceController,
                decoration: InputDecoration(labelText: 'Reference'),
              ),
              TextFormField(
                controller: _portalController,
                decoration: InputDecoration(labelText: 'Payment Portal URL'),
              ),
              ListTile(
                title: Text('Due Date: ${_dueDate.toLocal()}'),
                trailing: Icon(Icons.calendar_today),
                onTap: () async {
                  DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: _dueDate,
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2101),
                  );
                  if (picked != null) setState(() => _dueDate = picked);
                },
              ),
              DropdownButtonFormField<String>(
                value: _paymentType,
                items: ['one-time', 'recurring'].map((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (value) => setState(() => _paymentType = value!),
                decoration: InputDecoration(labelText: 'Payment Type'),
              ),
              if (_paymentType == 'recurring')
                DropdownButtonFormField<String>(
                  value: _frequency,
                  items: ['monthly', 'yearly'].map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                  onChanged: (value) => setState(() => _frequency = value),
                  decoration: InputDecoration(labelText: 'Frequency'),
                ),
              SwitchListTile(
                title: Text('Is Paid'),
                value: _isPaid,
                onChanged: (value) => setState(() => _isPaid = value),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveService,
                child: Text('Save'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}