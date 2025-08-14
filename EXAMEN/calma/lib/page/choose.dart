import 'package:flutter/material.dart';
import 'login.dart';

class ChooseRole extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Choisir un rôle")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            
            Image.asset('assets/images/logo.png', height: 150),
            SizedBox(height: 40),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LoginPage(role: 'admin')),
                    );
                  },
                  child: Column(
                    children: [
                      Image.asset('assets/images/admin.png', height: 100),
                      Text('ADMIN', style: TextStyle(fontSize: 20)),
                    ],
                  ),
                ),
                SizedBox(width: 40), 
                GestureDetector(
                  onTap: () {
                  
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => LoginPage(role: 'caissier')),
                    );
                  },
                  child: Column(
                    children: [
                      Image.asset('assets/images/ouvr.png', height: 100),
                      Text('CAISSIER', style: TextStyle(fontSize: 20)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
