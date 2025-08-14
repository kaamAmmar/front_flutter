import 'package:calma/page/validation';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PanierPage extends StatefulWidget {
  @override
  _PanierPageState createState() => _PanierPageState();
}

class _PanierPageState extends State<PanierPage> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> produits = [];
  List<Map<String, dynamic>> panier = [];
  String searchQuery = '';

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

  void _addToPanier(Map<String, dynamic> product) {
    setState(() {
      final index = panier.indexWhere((item) => item['id'] == product['id']);
      if (index != -1) {
        panier[index]['quantite'] += 1;
      } else {
        panier.add({
          ...product,
          'quantite': 1,
        });
      }
    });
  }

  double _calculateTotal() {
    return panier.fold(0.0, (total, item) {
      double prix = item['prix'] ?? 0.0;
      int quantite = item['quantite'] ?? 0;
      return total + prix * quantite;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> filteredProduits = produits.where((produit) {
      final nom = produit['nom']?.toLowerCase() ?? '';
      final search = searchQuery.toLowerCase();
      return nom.contains(search);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Panier"),
            Row(
              children: [
                Icon(Icons.shopping_cart),
                SizedBox(width: 5),
                Text('${panier.length}'),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Rechercher un produit',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredProduits.length,
              itemBuilder: (context, index) {
                final produit = filteredProduits[index];
                return Card(
                  child: ListTile(
                    leading: Image.network(
                      produit['image'] ?? 'https://via.placeholder.com/150',
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                    title: Text(produit['nom'] ?? 'Produit inconnu'),
                    subtitle: Text(
                      'Prix: ${produit['prix'] ?? 0.0} Dinar',
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.add_shopping_cart),
                      onPressed: () {
                        _addToPanier(produit);
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          Divider(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total: ${_calculateTotal()} Dinar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ValidationPage(panier: panier),
                      ),
                    );
                  },
                  child: Text("Valider la commande"),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
