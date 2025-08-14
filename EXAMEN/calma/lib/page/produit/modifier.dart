import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class ModifierPage extends StatefulWidget {
  final Map<String, dynamic> produit;

  ModifierPage({required this.produit});

  @override
  _ModifierPageState createState() => _ModifierPageState();
}

class _ModifierPageState extends State<ModifierPage> {
  final TextEditingController nomController = TextEditingController();
  final TextEditingController prixController = TextEditingController();
  File? _image;
  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    nomController.text = widget.produit['nom'];
    prixController.text = widget.produit['prix'].toString();
  }

  Future<void> _pickImage() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  Future<void> _uploadImageAndUpdateProduct() async {
    if (_image != null) {
      try {
        String fileName = DateTime.now().millisecondsSinceEpoch.toString();
        Reference ref = FirebaseStorage.instance.ref().child('produits/$fileName');
        UploadTask uploadTask = ref.putFile(_image!);

        await uploadTask.whenComplete(() async {
          String imageUrl = await ref.getDownloadURL();
          _updateProductInFirestore(imageUrl);
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Erreur lors du téléchargement de l'image : $e")),
        );
      }
    } else {
      _updateProductInFirestore(widget.produit['image']);
    }
  }

  Future<void> _updateProductInFirestore(String imageUrl) async {
    final String nom = nomController.text.trim();
    final double? prix = double.tryParse(prixController.text);

    if (nom.isNotEmpty && prix != null) {
      try {
        await FirebaseFirestore.instance
            .collection('produits')
            .doc(widget.produit['id'])
            .update({
          'nom': nom,
          'prix': prix,
          'image': imageUrl,
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Produit modifié avec succès!')),
        );
        // fer et maj
        Navigator.pop(context);                  
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de la modification : $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez entrer des informations valides.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Modifier le produit'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: nomController,
              decoration: InputDecoration(labelText: 'Nom du produit'),
            ),
            TextField(
              controller: prixController,
              decoration: InputDecoration(labelText: 'Prix du produit'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 20),
            _image == null
                ? widget.produit['image'] != null
                    ? Image.network(widget.produit['image'], height: 150) 
                    : Text("Aucune image")
                : Image.file(_image!, height: 150), 
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _pickImage,
              child: Text("Choisir une image"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _uploadImageAndUpdateProduct, 
              child: Text("Modifier le produit"),
            ),
          ],
        ),
      ),
    );
  }
}
