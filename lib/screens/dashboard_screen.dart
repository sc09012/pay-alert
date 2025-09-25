import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/service.dart';
import 'service_detail_screen.dart';
import 'add_edit_service_screen.dart';

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<List<Service>> _servicesFuture;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  void _loadServices() {
    _servicesFuture = DatabaseHelper().getServices();
  }

  void _refreshServices() {
    setState(() {
      _loadServices();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('PayAlert Dashboard'),
      ),
      body: FutureBuilder<List<Service>>(
        future: _servicesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(child: Text('No services found. Add one!'));
          } else {
            List<Service> services = snapshot.data!;
            return ListView.builder(
              itemCount: services.length,
              itemBuilder: (context, index) {
                Service service = services[index];
                return ListTile(
                  title: Text(service.name),
                  subtitle: Text('${service.category} - Due: ${service.dueDate.toLocal()} - \$${service.amount}'),
                  trailing: service.isPaid ? Icon(Icons.check_circle, color: Colors.green) : Icon(Icons.pending),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ServiceDetailScreen(service: service, onUpdate: _refreshServices),
                      ),
                    );
                  },
                );
              },
            );
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddEditServiceScreen(onSave: _refreshServices),
            ),
          );
        },
        child: Icon(Icons.add),
      ),
    );
  }
}