import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intern_task/model/profileModel.dart';
import 'package:intern_task/view/home_screen.dart';
import 'liked_profile_screen.dart';
import 'matches_details.dart';
import 'message_page.dart';
import 'profile_screen.dart';

class Dashboard extends StatefulWidget {
  @override
  _DashboardState createState() => _DashboardState();
  
}

class _DashboardState extends State<Dashboard> {
  int _currentIndex = 0;

  List<Profile> likedProfiles = [];

  final List<Profile> matches = [
    Profile(
      name: "Aditi",
      imagePath: "assets/image1.jpg",
      age: "24",
      city: "Pune",
      bio: "Loves reading, music & exploring new places.",
      distance: "3 km",
      interests: "Reading, Travel, Music",
    ),
    Profile(
      name: "Riya",
      imagePath: "assets/image2.jpg",
      age: "25",
      city: "Mumbai",
      bio: "Techie girl with a passion for food and photography.",
      distance: "5 km",
      interests: "Photography, Technology, Food",
    ),
    Profile(
      name: "Megha",
      imagePath: "assets/image3.jpg",
      age: "23",
      city: "Nagpur",
      bio: "Artist & animal lover. Introvert at heart.",
      distance: "7 km",
      interests: "Art, Animals, Nature",
    ),
    Profile(
      name: "Sneha",
      imagePath: "assets/image4.jpg",
      age: "26",
      city: "Nashik",
      bio: "Love long conversations and deep connections.",
      distance: "10 km",
      interests: "Philosophy, Psychology, Coffee",
    ),
    Profile(
      name: "Tina",
      imagePath: "assets/image5.jpg",
      age: "27",
      city: "Thane",
      bio: "Family-oriented and career-focused.",
      distance: "12 km",
      interests: "Career, Family, Fitness",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(matches: matches,
       onLike: (profile) {
      if (!likedProfiles.contains(profile)) {
        setState(() {
          likedProfiles.add(profile);
        }
        );
      }
  }),
      LikedProfilesScreen(likedProfiles: likedProfiles),
      MessagePage(),
      ProfileScreen(),
    ];

    return Scaffold(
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
        child: IndexedStack(
          index: _currentIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(),
    );
  }

  Widget _buildBottomNavBar() {
    return Container(
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 10),
        ],
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          selectedItemColor: const Color.fromARGB(255, 132, 68, 93),
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          elevation: 10,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
              activeIcon: Icon(Icons.home, color: Color.fromARGB(255, 235, 5, 128)),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.favorite_border),
              label: 'Liked Profile',
              activeIcon: Icon(Icons.favorite, color: Color.fromARGB(255, 235, 5, 128)),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.chat_bubble_outline),
              label: 'Chat',
              activeIcon: Icon(Icons.chat, color: Color.fromARGB(255, 235, 5, 128)),
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              label: 'Profile',
              activeIcon: Icon(Icons.person, color: Color.fromARGB(255, 235, 5, 128)),
            ),
          ],
        ),
      ),
    );
  }
}

// Matches Screen Widget
class MatchesScreen extends StatelessWidget {
  final List<Profile> matches;

  const MatchesScreen({required this.matches, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  "Matched Profiles",
                  style: GoogleFonts.nunito(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 235, 5, 128),
                  ),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: matches.length,
                  itemBuilder: (context, index) {
                    final match = matches[index];
                    return _buildMatchListItem(context, match);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMatchListItem(BuildContext context, Profile match) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          radius: 30,
          backgroundImage: AssetImage(match.imagePath),
        ),
        title: Text(
          "${match.name}, ${match.age}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(match.city),
            const SizedBox(height: 4),
            Text(
              match.interests,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(match.distance, style: const TextStyle(color: Colors.grey)),
            const Icon(Icons.favorite, color: Color.fromARGB(255, 213, 38, 117)),
          ],
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => MatchDetailsScreen(profile: match),
            ),
          );
        },
      ),
    );
  }
}
