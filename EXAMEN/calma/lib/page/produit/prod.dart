import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ajouter.dart';
import 'modifier.dart';

class ProduitPage extends StatefulWidget {
  @override
  _ProduitPageState createState() => _ProduitPageState();
}

class _ProduitPageState extends State<ProduitPage> with SingleTickerProviderStateMixin {
  TabController? _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Gestion des Produits'),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Café'),
            Tab(text: 'Jus'),
            Tab(text: 'Gâteau'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryView('cafe'),
          _buildCategoryView('jus'),
          _buildCategoryView('gateau'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color.fromARGB(255, 134, 83, 7),
        child: Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AjouterPage()),
          );
        },
      ),
    );
  }

  Widget _buildCategoryView(String category) {
    return StreamBuilder(
      stream: FirebaseFirestore.instance
          .collection('produits')
          .where('categorie', isEqualTo: category)
          .snapshots(),
      builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(child: Text('Aucun produit trouvé pour $category'));
        }
        final produits = snapshot.data!.docs;
        return GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1,
          ),
          padding: const EdgeInsets.all(10),
          itemCount: produits.length,
          itemBuilder: (context, index) {
            final produit = produits[index].data() as Map<String, dynamic>;
            return _buildImageCard(
              produit['image'],
              context,
              produit['prix'].toString(),
              produit['nom'],
              produits[index].id,
            );
          },
        );
      },
    );
  }

  Widget _buildImageCard(String imagePath, BuildContext context, String price, String productName, String id) {
    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: NetworkImage(imagePath),
              fit: BoxFit.cover,
            ),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        Positioned(
          bottom: 40,
          left: 10,
          child: Container(
            padding: const EdgeInsets.all(5),
            color: Colors.black.withOpacity(0.6),
            child: Text(
              '$price Dinar',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 10,
          left: 10,
          child: Text(
            productName,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        // Icône Modifier
        Positioned(
          bottom: 10,
          right: 60,
          child: IconButton(
            icon: Icon(Icons.edit, color: Colors.white),
            onPressed: () async {
              final selectedProduit = {
                'id': id,
                'nom': productName,
                'prix': price,
                'image': imagePath,
              };
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ModifierPage(produit: selectedProduit),
                ),
              );
            },
          ),
        ),
        // Icône Supprimer
        Positioned(
          bottom: 10,
          right: 10,
          child: IconButton(
            icon: Icon(Icons.delete, color: Colors.red),
            onPressed: () {
              _confirmDelete(context, id, productName);
            },
          ),
        ),
      ],
    );
  }
  void _confirmDelete(BuildContext context, String id, String productName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirmer la suppression'),
          content: Text('Êtes-vous sûr de vouloir supprimer "$productName" ?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); 
              },
              child: Text('Non'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop(); 
                await _deleteProduct(id); 
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: Text('Oui'),
            ),
          ],
        );
      },
    );
  }
  Future<void> _deleteProduct(String id) async {
    try {
      await FirebaseFirestore.instance.collection('produits').doc(id).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Produit supprimé avec succès.')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors de la suppression du produit.')),
      );
    }
  }
}
