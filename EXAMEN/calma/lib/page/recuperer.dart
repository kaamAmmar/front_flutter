import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:video_player/video_player.dart';

class RecupererPage extends StatefulWidget {
  final String role;

  RecupererPage({required this.role});

  @override
  _RecupererPageState createState() => _RecupererPageState();
}

class _RecupererPageState extends State<RecupererPage> {
  TextEditingController emailController = TextEditingController();
  bool _isEmailValid = true;
  bool _emailExist = true;
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset('assets/videos/back.mp4')
      ..initialize().then((_) {
        setState(() {
          _controller.play();
          _controller.setLooping(true);
        });
      });
  }

  @override
  void dispose() {
    // Dispose les contrôleurs pour éviter les fuites de mémoire
    _controller.dispose();
    emailController.dispose();
    super.dispose();
  }

  Future<void> _sendPasswordResetEmail() async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: emailController.text.trim(),
      );
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Récupération de compte effectuée")),
      );
      Navigator.pop(context); // Retour à la page de connexion après envoi du lien
    } catch (e) {
      setState(() {
        _emailExist = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Email n'existe pas")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Récupérer compte"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Affichage du fond vidéo
          _controller.value.isInitialized
              ? Positioned.fill(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_controller.value.isPlaying) {
                          _controller.pause();
                        } else {
                          _controller.play();
                        }
                      });
                    },
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: _controller.value.size.width,
                        height: _controller.value.size.height,
                        child: VideoPlayer(_controller),
                      ),
                    ),
                  ),
                )
              : Center(child: CircularProgressIndicator()),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                widget.role.toLowerCase() == 'admin'
                    ? Image.asset('assets/images/admin.png', height: 100)
                    : Image.asset('assets/images/ouvr.png', height: 100),
                SizedBox(height: 20),

                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: "Entrer votre email",
                    errorText:
                        _isEmailValid ? null : "Veuillez entrer un email valide",
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.7),
                  ),
                ),
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _isEmailValid = emailController.text.contains('@');
                    });

                    if (_isEmailValid) {
                      _sendPasswordResetEmail();
                    }
                  },
                  child: Text("Récupérer compte"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color.fromARGB(255, 184, 192, 199),
                  ),
                ),
                SizedBox(height: 20),
                if (!_emailExist)
                  Text(
                    "Email n'existe pas dans notre base de données",
                    style: TextStyle(color: Colors.red),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
