import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AjouterPage extends StatefulWidget {
  final DocumentSnapshot? produit; 
  final Function()? onProduitSauvegarde; 

  AjouterPage({this.produit, this.onProduitSauvegarde});

  @override
  _AjouterPageState createState() => _AjouterPageState();
}

class _AjouterPageState extends State<AjouterPage> {
  final TextEditingController nomController = TextEditingController();
  final TextEditingController prixController = TextEditingController();
  final TextEditingController imageUrlController = TextEditingController();
  String? _categorie; 
  final List<String> categories = ['Café', 'Jus', 'Gâteau'];

  @override
  void initState() {
    super.initState();

    if (widget.produit != null) {
      final data = widget.produit!.data() as Map<String, dynamic>;
      nomController.text = data['nom'] ?? '';
      prixController.text = data['prix']?.toString() ?? '';
      imageUrlController.text = data['image'] ?? '';
      _categorie = data['categorie'];
    }
  }

  
  Future<void> _saveProductToFirestore() async {
    final String nom = nomController.text.trim();
    final double? prix = double.tryParse(prixController.text);
    final String? categorie = _categorie;
    final String imageUrl = imageUrlController.text.trim();

    if (nom.isNotEmpty && prix != null && categorie != null) {
      try {
        if (widget.produit == null) {
          await FirebaseFirestore.instance.collection('produits').add({
            'nom': nom,
            'prix': prix,
            'image': imageUrl.isNotEmpty ? imageUrl : '',
            'categorie': categorie,
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Produit ajouté avec succès!')),
          );
        } else {
       
          await widget.produit!.reference.update({
            'nom': nom,
            'prix': prix,
            'image': imageUrl.isNotEmpty ? imageUrl : '',
            'categorie': categorie,
          });

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Produit modifié avec succès!')),
          );
        }

        
        widget.onProduitSauvegarde?.call();
        Navigator.pop(context, true); 
      } catch (e) {
        print("Erreur lors de la sauvegarde du produit: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la sauvegarde du produit')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez remplir tous les champs correctement')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.produit == null
            ? 'Ajouter un produit'
            : 'Modifier le produit'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nomController,
                decoration: InputDecoration(labelText: 'Nom du produit'),
              ),
              SizedBox(height: 16),

              TextField(
                controller: prixController,
                decoration: InputDecoration(labelText: 'Prix du produit'),
                keyboardType: TextInputType.number,
              ),
              SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(labelText: 'Catégorie'),
                value: _categorie,
                items: categories.map((String categorie) {
                  return DropdownMenuItem<String>(
                    value: categorie,
                    child: Text(categorie),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    _categorie = newValue;
                  });
                },
              ),
              SizedBox(height: 16),

              TextField(
                controller: imageUrlController,
                decoration: InputDecoration(labelText: 'URL de l\'image'),
                keyboardType: TextInputType.url,
              ),
              SizedBox(height: 16),

              imageUrlController.text.isNotEmpty
                  ? Image.network(
                      imageUrlController.text,
                      height: 150,
                      errorBuilder: (context, error, stackTrace) =>
                          Text("Image non valide"),
                    )
                  : Text("Aucune image chargée"),
              SizedBox(height: 16),
              ElevatedButton(
                onPressed: _saveProductToFirestore,
                child: Text(widget.produit == null
                    ? "Ajouter le produit"
                    : "Modifier le produit"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
