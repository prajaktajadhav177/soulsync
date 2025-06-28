import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intern_task/view/matches_details.dart';
import '../model/profileModel.dart';  

class LikedProfilesScreen extends StatefulWidget {
  final List<Profile> likedProfiles;

  const LikedProfilesScreen({required this.likedProfiles, Key? key}) : super(key: key);

  @override
  State<LikedProfilesScreen> createState() => _LikedProfilesScreenState();
}

class _LikedProfilesScreenState extends State<LikedProfilesScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
  backgroundColor: Colors.transparent,
  body: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 40), // top padding for status bar space
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          'Liked Profiles',
          style: GoogleFonts.nunito(
             fontSize: 28,
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 235, 5, 128),
          ),
        ),
      ),
      Expanded(
        child: widget.likedProfiles.isEmpty
            ? Center(
                child: Text(
                  "No liked profiles yet.",
                  style: GoogleFonts.quicksand(fontSize: 25,
                  fontWeight: FontWeight.bold,
                   color: const Color.fromARGB(255, 73, 1, 1)),
                ),
              )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: widget.likedProfiles.length,
              itemBuilder: (context, index) {
                final profile = widget.likedProfiles[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(12),
                    leading: CircleAvatar(
                      radius: 30,
                      backgroundImage: AssetImage(profile.imagePath),
                    ),
                    title: Text(
                      "${profile.name}, ${profile.age}",
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      profile.city,
                      style: const TextStyle(color: Colors.grey),
                    ),
                    trailing: const Icon(Icons.favorite, color: Color.fromARGB(255, 213, 38, 117)),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => MatchDetailsScreen(profile: profile),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    )
    ]));
  }
}
