import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_player/video_player.dart';
import 'package:calma/page/login.dart';

class RegistrePage extends StatefulWidget {
  final String role;

  RegistrePage({required this.role});

  @override
  _RegistrePageState createState() => _RegistrePageState();
}

class _RegistrePageState extends State<RegistrePage> {
  final _formKey = GlobalKey<FormState>();
  late VideoPlayerController _controller;
  late String videoPath;

  TextEditingController nomController = TextEditingController();
  TextEditingController prenomController = TextEditingController();
  TextEditingController dateNaissanceController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    videoPath = widget.role == 'admin'
        ? 'assets/videos/back.mp4'
        : 'assets/videos/back.mp4';

    _controller = VideoPlayerController.asset(videoPath)
      ..initialize().then((_) {
        setState(() {
          _controller.play();
          _controller.setLooping(true);
        });
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    nomController.dispose();
    prenomController.dispose();
    dateNaissanceController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _registerUser() async {
    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );
      User? user = userCredential.user;
      print("User registered: ${user?.email}");
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => LoginPage(role: widget.role),
        ),
      );
    } catch (e) {
      
      print("Registration failed: $e");
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text("Error"),
          content: Text(e.toString()),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("OK"),
            ),
          ],
        ),
      );
    }
  }
  String? _validateName(String? value) {
    if (value == null || value.isEmpty) {
      return "Ce champ est obligatoire";
    }
    if (!RegExp(r'^[a-zA-Z]+$').hasMatch(value)) {
      return "Le nom doit contenir uniquement des lettres (a-z, A-Z)";
    }
    return null;
  }

  String? _validateFirstName(String? value) {
    if (value == null || value.isEmpty) {
      return "Ce champ est obligatoire";
    }
    if (!RegExp(r'^[a-zA-Z]+$').hasMatch(value)) {
      return "Le prénom doit contenir uniquement des lettres (a-z, A-Z)";
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Inscription - ${widget.role}"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Background video
          _controller.value.isInitialized
              ? Positioned.fill(
                  child: FittedBox(
                    fit: BoxFit.cover,
                    child: SizedBox(
                      width: _controller.value.size.width,
                      height: _controller.value.size.height,
                      child: VideoPlayer(_controller),
                    ),
                  ),
                )
              : Center(child: CircularProgressIndicator()),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
               child: ListView(
                children: [

                  Image.asset(
                    widget.role == 'admin'
                        ? 'assets/images/admin.png'
                        : 'assets/images/ouvr.png',
                    height: 100,
                  ),
                  SizedBox(height: 20),
                  _buildTextField(
                    controller: nomController,
                    label: "Nom",
                    validator: _validateName,
                  ),
                  SizedBox(height: 16),
                  _buildTextField(
                    controller: prenomController,
                    label: "Prenom",
                    validator: _validateFirstName,
                  ),
                  SizedBox(height: 16),
                  // Birthdate field
                  _buildTextField(
                    controller: dateNaissanceController,
                    label: "Date de naissance",
                    readOnly: true,
                    hintText: "JJ/MM/AAAA",
                    onTap: () async {
                      DateTime? pickedDate = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime(1920),
                        lastDate: DateTime.now(),
                      );
                      if (pickedDate != null) {
                        setState(() {
                          dateNaissanceController.text =
                              "${pickedDate.day}/${pickedDate.month}/${pickedDate.year}";
                        });
                      }
                    },
                    validator: (value) =>
                        value == null || value.isEmpty ? "La date de naissance est obligatoire" : null,
                  ),
                  SizedBox(height: 16),
                  // Email field
                  _buildTextField(
                    controller: emailController,
                    label: "Email",
                    validator: (value) =>
                        value == null || !value.contains('@') ? "Veuillez entrer un email valide" : null,
                  ),
                  SizedBox(height: 16),
                  // Password field
                  _buildTextField(
                    controller: passwordController,
                    label: "Mot de passe",
                    obscureText: true,
                    validator: (value) => value == null || value.length < 6
                        ? "Le mot de passe doit contenir au moins 6 caractères"
                        : null,
                  ),
                  SizedBox(height: 16),
                  // Confirm password field
                  _buildTextField(
                    controller: confirmPasswordController,
                    label: "Confirmer le mot de passe",
                    obscureText: true,
                    validator: (value) =>
                        value != passwordController.text ? "Les mots de passe ne correspondent pas" : null,
                  ),
                  SizedBox(height: 16),
                  // Register button
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _registerUser();
                      }
                    },
                    child: Text("S'inscrire", style: TextStyle(color: Colors.black)),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Utility function for creating text fields
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hintText,
    bool obscureText = false,
    bool readOnly = false,
    VoidCallback? onTap,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white),
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.white70),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white),
        ),
      ),
      obscureText: obscureText,
      readOnly: readOnly,
      onTap: onTap,
      validator: validator,
    );
  }
}
