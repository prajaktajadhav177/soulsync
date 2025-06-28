import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intern_task/view/login_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _appVersion = 'Loading...';

  @override
  void initState() {
    super.initState();
    _loadAppVersion();
  }

  Future<void> _loadAppVersion() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      // Example of random-ish version value
      _appVersion = "${info.version}+rev42";
    });
  }

  void _logout(BuildContext context) async {
    await FirebaseAuth.instance.signOut();
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    const mainTextColor = Color.fromARGB(255, 73, 1, 1);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 246, 243, 243),
              Color.fromARGB(255, 234, 17, 74),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            children: [
              Text(
                'Settings',
                style: GoogleFonts.nunito(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color.fromARGB(255, 235, 5, 128),
                ),
              ),
              const SizedBox(height: 30),

              _buildSettingTile(
                icon: Icons.info_outline,
                title: 'App Version',
                subtitle: _appVersion,
                textColor: mainTextColor,
              ),
              const Divider(),

              _buildSettingTile(
                icon: Icons.lock_outline,
                title: 'Privacy Policy',
                onTap: () {},
                textColor: mainTextColor,
              ),
              const Divider(),

              _buildSettingTile(
                icon: Icons.notifications_outlined,
                title: 'Notifications',
                onTap: () {},
                textColor: mainTextColor,
              ),
              const Divider(),

              _buildSettingTile(
                icon: Icons.account_circle_outlined,
                title: 'Account Settings',
                onTap: () {},
                textColor: mainTextColor,
              ),
              const Divider(),

              _buildSettingTile(
                icon: Icons.help_outline,
                title: 'Help & Support',
                onTap: () {},
                textColor: mainTextColor,
              ),
              const Divider(),

              _buildSettingTile(
                icon: Icons.star_border,
                title: 'Rate Us',
                onTap: () {},
                textColor: mainTextColor,
              ),
              const Divider(),

              _buildSettingTile(
                icon: Icons.description_outlined,
                title: 'Terms of Service',
                onTap: () {},
                textColor: mainTextColor,
              ),
              const Divider(),

              _buildSettingTile(
                icon: Icons.logout,
                title: 'Logout',
                onTap: () =>{
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (context)=> LoginScreen()))
                } ,
                textColor: mainTextColor,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
    Color textColor = Colors.black87,
  }) {
    return ListTile(
      leading: Icon(icon, color: const Color.fromARGB(255, 73, 1, 1)),
      title: Text(
        title,
        style: GoogleFonts.quicksand(
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
      subtitle: subtitle != null
          ? Text(subtitle, style: GoogleFonts.quicksand(color: textColor))
          : null,
      trailing: onTap != null ? const Icon(Icons.arrow_forward_ios, size: 16) : null,
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: Colors.white.withOpacity(0.2),
    );
  }
}
