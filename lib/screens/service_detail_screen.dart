import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:path/path.dart' as path;
import '../models/service.dart';
import '../database/database_helper.dart';
import '../utils/utils.dart';
import 'add_edit_service_screen.dart';

class ServiceDetailScreen extends StatefulWidget {
  final Service service;
  final VoidCallback onUpdate;

  ServiceDetailScreen({required this.service, required this.onUpdate});

  @override
  _ServiceDetailScreenState createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends State<ServiceDetailScreen> {
  late Service _service;

  @override
  void initState() {
    super.initState();
    _service = widget.service;
  }

  void _markAsPaid() async {
    _service.isPaid = true;
    await DatabaseHelper().updateService(_service);
    if (_service.paymentType == 'recurring' && _service.frequency != null) {
      DateTime nextDueDate = _calculateNextDueDate(_service.dueDate, _service.frequency!);
      Service newService = Service(
        name: _service.name,
        category: _service.category,
        dueDate: nextDueDate,
        amount: _service.amount,
        reference: _service.reference,
        paymentPortalUrl: _service.paymentPortalUrl,
        isPaid: false,
        paymentType: _service.paymentType,
        frequency: _service.frequency,
      );
      await DatabaseHelper().insertService(newService);
    }
    widget.onUpdate();
    Navigator.pop(context);
  }

  DateTime _calculateNextDueDate(DateTime current, String frequency) {
    switch (frequency.toLowerCase()) {
      case 'monthly':
        return DateTime(current.year, current.month + 1, current.day);
      case 'yearly':
        return DateTime(current.year + 1, current.month, current.day);
      default:
        return current.add(Duration(days: 30)); // default monthly
    }
  }

  void _attachReceipt() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery); // or camera
    if (pickedFile != null) {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = path.basename(pickedFile.path);
      final savedImage = await File(pickedFile.path).copy('${directory.path}/$fileName');
      _service.receiptUrl = savedImage.path;
      await DatabaseHelper().updateService(_service);
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_service.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Category: ${_service.category}'),
            Text('Due Date: ${_service.dueDate.toLocal()}'),
            Text('Amount: \$${_service.amount}'),
            if (_service.reference != null) Text('Reference: ${_service.reference}'),
            if (_service.paymentPortalUrl != null) Text('Portal: ${_service.paymentPortalUrl}'),
            Text('Paid: ${_service.isPaid ? 'Yes' : 'No'}'),
            Text('Type: ${_service.paymentType}'),
            if (_service.frequency != null) Text('Frequency: ${_service.frequency}'),
            if (_service.receiptUrl != null) Text('Receipt: Attached'),
            SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AddEditServiceScreen(service: _service, onSave: widget.onUpdate),
                      ),
                    ).then((_) => setState(() {}));
                  },
                  child: Text('Edit'),
                ),
                if (!_service.isPaid)
                  ElevatedButton(
                    onPressed: _markAsPaid,
                    child: Text('Mark as Paid'),
                  ),
                if (_service.reference != null)
                  ElevatedButton(
                    onPressed: () => Utils.copyToClipboard(_service.reference!),
                    child: Text('Copy Reference'),
                  ),
                if (_service.paymentPortalUrl != null)
                  ElevatedButton(
                    onPressed: () => Utils.launchUrl(_service.paymentPortalUrl!),
                    child: Text('Go to Portal'),
                  ),
                ElevatedButton(
                  onPressed: _attachReceipt,
                  child: Text('Attach Receipt'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}