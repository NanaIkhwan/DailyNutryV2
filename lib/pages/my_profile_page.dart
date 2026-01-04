import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class MyProfilePage extends StatefulWidget {
  const MyProfilePage({Key? key}) : super(key: key);

  @override
  State<MyProfilePage> createState() => _MyProfilePageState();
}

class _MyProfilePageState extends State<MyProfilePage> {
  final user = FirebaseAuth.instance.currentUser;
  final picker = ImagePicker();
  bool uploading = false;

  Future<void> _changePhoto() async {
    try {
      final img = await picker.pickImage(source: ImageSource.gallery);
      if (img == null) return;

      setState(() => uploading = true);

      final ref = FirebaseStorage.instance
          .ref("profile_photos/${user!.uid}.jpg");

      await ref.putFile(File(img.path));
      final url = await ref.getDownloadURL();

      await user!.updatePhotoURL(url);
      await user!.reload();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Foto profil diperbarui")),
      );
    } finally {
      if (mounted) setState(() => uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final u = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: isDark ? theme.colorScheme.background : Colors.grey.shade50,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        title: const Text("Profil Saya", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        flexibleSpace: _gradient(theme),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _avatar(theme, isDark, u),
          const SizedBox(height: 20),
          Text(
            u?.displayName ?? "Pengguna",
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          _emailBadge(theme, isDark, u),
          const SizedBox(height: 32),
          _section("Informasi Akun", theme),
          const SizedBox(height: 16),
          _infoCard(theme, isDark, u),
          const SizedBox(height: 24),
          _tips(theme, isDark, u),
        ],
      ),
    );
  }

  // ================= HELPERS =================

  Widget _gradient(ThemeData t) => Container(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [t.colorScheme.primary, t.colorScheme.primary.withOpacity(0.8)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
  );

  Widget _avatar(ThemeData t, bool isDark, User? u) => Center(
    child: Stack(
      children: [
        CircleAvatar(
          radius: 70,
          backgroundColor: t.colorScheme.primary,
          backgroundImage:
          u?.photoURL != null ? NetworkImage(u!.photoURL!) : null,
          child: u?.photoURL == null
              ? const Icon(Icons.person, size: 60, color: Colors.white)
              : null,
        ),
        Positioned(
          bottom: 0,
          right: 0,
          child: InkWell(
            onTap: uploading ? null : _changePhoto,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: t.colorScheme.primary,
              child: uploading
                  ? const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Icon(Icons.camera_alt, size: 18, color: Colors.white),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _emailBadge(ThemeData t, bool isDark, User? u) => Center(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: t.colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.email, size: 14, color: t.colorScheme.primary),
          const SizedBox(width: 6),
          Text(u?.email ?? "-", style: const TextStyle(fontSize: 13)),
        ],
      ),
    ),
  );

  Widget _section(String text, ThemeData t) => Row(
    children: [
      Container(width: 4, height: 18, color: t.colorScheme.primary),
      const SizedBox(width: 10),
      Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    ],
  );

  Widget _infoCard(ThemeData t, bool isDark, User? u) => Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    child: Column(
      children: [
        ListTile(
          leading: const Icon(Icons.email),
          title: const Text("Email"),
          subtitle: Text(u?.email ?? "-"),
        ),
        const Divider(height: 1),
        ListTile(
          leading: Icon(
            u?.emailVerified == true ? Icons.verified : Icons.warning,
            color: u?.emailVerified == true ? Colors.green : Colors.orange,
          ),
          title: const Text("Status Akun"),
          subtitle: Text(
            u?.emailVerified == true
                ? "Email terverifikasi"
                : "Belum terverifikasi",
          ),
        ),
      ],
    ),
  );

  Widget _tips(ThemeData t, bool isDark, User? u) {
    if (u?.emailVerified == true) return const SizedBox();
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: const [
          Icon(Icons.tips_and_updates, color: Colors.blue),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              "Verifikasi email Anda untuk keamanan akun yang lebih baik",
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}