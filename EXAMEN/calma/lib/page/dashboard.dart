import 'package:calma/page/pannier.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'produit/prod.dart';

class DashboardPage extends StatefulWidget {
  final String role;

  DashboardPage({required this.role});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String selectedPeriod = 'Aujourd\'hui';
  List<Map<String, dynamic>> produits = [];

  @override
  void initState() {
    super.initState();
    _fetchProducts();
  }

  Future<void> _fetchProducts() async {
    try {
      final productsSnapshot = await _firestore.collection('produits').get();
      final productData = productsSnapshot.docs.map((doc) {
        return {
          'id': doc.id,
          ...doc.data() as Map<String, dynamic>,
        };
      }).toList();

      setState(() {
        produits = productData;
      });
    } catch (e) {
      print("Erreur lors du chargement des produits : $e");
    }
  }

  List<Map<String, dynamic>> _filterProductsByPeriod(List<Map<String, dynamic>> products) {
    DateTime now = DateTime.now();
    DateTime startDate;

    if (selectedPeriod == 'Aujourd\'hui') {
      startDate = DateTime(now.year, now.month, now.day);
    } else if (selectedPeriod == 'Cette semaine') {
      startDate = now.subtract(Duration(days: now.weekday - 1));
    } else if (selectedPeriod == 'Ce mois') {
      startDate = DateTime(now.year, now.month, 1);
    } else {
      startDate = DateTime(2000);
    }

    return products.where((product) {
      final productDate = product['date'] is Timestamp
          ? (product['date'] as Timestamp).toDate()
          : null;

      return productDate != null && productDate.isAfter(startDate.subtract(Duration(days: 1)));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Dashboard - ${widget.role}"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () {
              _logout(context);
            },
          ),
        ],
      ),
      drawer: _buildDrawer(),
      body: Center(
        child: _buildDashboard(),
      ),
    );
  }

  Widget _buildDashboard() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          DropdownButton<String>(
            value: selectedPeriod,
            onChanged: (String? newValue) {
              setState(() {
                selectedPeriod = newValue!;
              });
            },
            items: <String>['Aujourd\'hui', 'Cette semaine', 'Ce mois']
                .map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
          SizedBox(height: 20),
          Expanded(
            child: produits.isEmpty
                ? Center(child: CircularProgressIndicator())
                : SingleChildScrollView(
                    child: DataTable(
                      columnSpacing: 20.0,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.black, width: 1),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      columns: const <DataColumn>[
                        DataColumn(label: Text('Image')),
                        DataColumn(label: Text('Produit')),
                        DataColumn(label: Text('Prix Unitaire (Dinar)')),
                        DataColumn(label: Text('Quantité')),
                        DataColumn(label: Text('Total (Dinar)')),
                      ],
                      rows: _filterProductsByPeriod(produits).map((product) {
                        double prix = (product['prix'] is double) ? product['prix'] : 0.0;
                        int quantite = (product['quantite'] is int) ? product['quantite'] : 0;
                        double total = prix * quantite;

                        return DataRow(cells: [
                          DataCell(
                            Image.network(
                              product['image'] ?? 'https://via.placeholder.com/150',
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            ),
                          ),
                          DataCell(Text(product['nom'] ?? 'Produit inconnu')),
                          DataCell(Text(prix.toString())),
                          DataCell(Text(quantite.toString())),
                          DataCell(Text(total.toString())),
                        ]);
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: BoxDecoration(
              color: const Color.fromARGB(255, 94, 47, 4),
            ),
            child: Image.asset(
              'assets/images/logo.png',
              height: 50,
            ),
          ),
          ListTile(
            leading: Icon(Icons.dashboard),
            title: Text('Dashboard'),
            onTap: () {
              Navigator.pushReplacementNamed(context, '/dashboard/${widget.role}');
            }, 
          ),
          if (widget.role == 'cashier') ...[
            ListTile(
              leading: Icon(Icons.shopping_cart),
              title: Text('Commande'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => PanierPage()),
                );
              },
            ),
          ],
          if (widget.role == 'admin') ...[
            ListTile(
              leading: Icon(Icons.add_box),
              title: Text('Produit'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProduitPage()),
                );
              },
            ),
          ],
          ListTile(
            leading: Icon(Icons.exit_to_app),
            title: Text('Logout'),
            onTap: () {
              _logout(context);
            },
          ),
        ],
      ),
    );
  }

  void _logout(BuildContext context) {
    Navigator.pushReplacementNamed(context, '/login/${widget.role}');
  }
}
