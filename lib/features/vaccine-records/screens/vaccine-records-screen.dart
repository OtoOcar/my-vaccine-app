import 'package:flutter/material.dart';
import 'package:my_vaccine_app/features/shared/shared.dart';

class VaccineRecordsScreen extends StatelessWidget {
  final scaffoldKey = GlobalKey<ScaffoldState>();

  VaccineRecordsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: SideMenu(scaffoldKey: scaffoldKey),
      appBar: AppBar(
        title: Text('Vaccination records'),
      ),
      body: Container(
          // Add your widget tree here
          ),
    );
  }
}
