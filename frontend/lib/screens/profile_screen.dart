import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import 'home_screen.dart';

class ProfileScreen extends StatefulWidget {
  final User? user;

  const ProfileScreen({super.key, this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  User? _currentUser;
  bool _isLoading = false;
  String _username = '';
  String _email = '';

  @override
  void initState() {
    super.initState();
    _currentUser = widget.user;
    if (_currentUser != null) {
      _username = _currentUser!.username;
      _email = _currentUser!.email;
      _usernameController.text = _username;
      _emailController.text = _email;
    } else {
      _usernameController.addListener(_updateFields);
      _emailController.addListener(_updateFields);
    }
  }

  void _updateFields() {
    if (mounted) {
      setState(() {
        _username = _usernameController.text.trim();
        _email = _emailController.text.trim();
      });
    }
  }

  Future<void> _registerUser() async {
    final username = _username.trim();
    final email = _email.trim();

    if (username.isEmpty || email.isEmpty) {
      _showMessage('Veuillez remplir tous les champs', isError: true);
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      _showMessage('Email invalide', isError: true);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = await _apiService.registerUser(username, email);

      if (!mounted) return;

      setState(() {
        _currentUser = user;
        _isLoading = false;
      });

      _showMessage('Bienvenue ${user.username} ! 🎉', isError: false);

      await Future.delayed(const Duration(milliseconds: 1200));

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => HomeScreen(user: user)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage('Erreur: ${e.toString().replaceAll('Exception: ', '')}',
          isError: true);
    }
  }

  void _showMessage(String message, {required bool isError}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).removeCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
            isError ? const Color(0xFFFF4757) : const Color(0xFF2ED573),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  Widget _buildAvatar({double size = 100}) {
    final avatarUrl = _currentUser?.avatar ??
        'https://api.dicebear.com/7.x/avataaars/svg?seed=${_username.isEmpty ? "guest" : _username}';

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF6C63FF), width: 4),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6C63FF).withOpacity(0.25),
            blurRadius: 12,
            spreadRadius: 3,
          ),
        ],
      ),
      child: ClipOval(
        child: CachedNetworkImage(
          imageUrl: avatarUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) => const CircularProgressIndicator(),
          errorWidget: (context, url, error) => const Icon(
            Icons.person,
            color: Color(0xFF6C63FF),
            size: 50,
          ),
        ),
      ),
    );
  }

  Widget _buildRegistrationForm() {
    return Stack(
      children: [
        Container(
          height: 240,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.only(
              bottomLeft: Radius.circular(40),
              bottomRight: Radius.circular(40),
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 60),
                const Text(
                  'Bienvenue ! 👋',
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Crée ton compte pour profiter de la plateforme',
                  style: TextStyle(fontSize: 16, color: Colors.white70),
                ),
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.12),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      _buildAvatar(size: 110),
                      const SizedBox(height: 24),
                      TextField(
                        controller: _usernameController,
                        decoration: const InputDecoration(
                          labelText: "Nom d'utilisateur",
                          prefixIcon: Icon(Icons.person),
                        ),
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: "Email",
                          prefixIcon: Icon(Icons.email),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: _isLoading ? null : _registerUser,
                          icon: const Icon(Icons.person_add),
                          label: Text(
                            _isLoading ? 'Création...' : 'Créer mon compte',
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (_) => HomeScreen(
                                  user: User(
                                id: 'guest_${DateTime.now().millisecondsSinceEpoch}',
                                username: 'Invité',
                                email: 'invite@example.com',
                                avatar:
                                    'https://api.dicebear.com/7.x/avataaars/svg?seed=invite',
                                createdAt: DateTime.now(),
                              )),
                            ),
                          );
                        },
                        child: const Text(
                          "Continuer sans compte →",
                          style: TextStyle(
                            color: Color(0xFF6C63FF),
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
        if (_isLoading)
          Container(
            color: Colors.black38,
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _buildProfileInfo() {
    if (_currentUser == null) return const SizedBox();

    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 220,
          pinned: true,
          flexibleSpace: FlexibleSpaceBar(
            title: Text(
              _currentUser!.username,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold),
            ),
            background: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFFFF6584)],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildAvatar(size: 90),
                    const SizedBox(height: 12),
                    Text(
                      '@${_currentUser!.username}',
                      style: const TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(20),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              Card(
                child: ListTile(
                  leading: const Icon(Icons.person, color: Color(0xFF6C63FF)),
                  title: const Text("Nom d'utilisateur"),
                  subtitle: Text(_currentUser!.username),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.email, color: Color(0xFFFF6584)),
                  title: const Text("Email"),
                  subtitle: Text(_currentUser!.email),
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.home),
                  label: const Text("Retour à l'accueil"),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfileScreen(user: null),
                      ),
                    );
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text("Se déconnecter"),
                ),
              ),
            ]),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:
          _currentUser == null ? _buildRegistrationForm() : _buildProfileInfo(),
    );
  }
}
