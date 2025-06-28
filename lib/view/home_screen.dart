
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intern_task/model/profileModel.dart';
import 'package:intern_task/view/dashboard.dart';
import 'package:intern_task/view/matches_details.dart';
import 'package:intern_task/view/profile_screen.dart';
import 'package:intern_task/data/profileData.dart';


class HomeScreen extends StatefulWidget {
  final List<Profile> matches;
  final Function(Profile) onLike;
  
  const HomeScreen({required this.matches,required this.onLike, Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedFilter = 0;
  final List<String> filters = ["All", "Nearby", "Popular", "New"];
  final ScrollController _scrollController = ScrollController();



  String? userName;
bool isLoading = true;

@override
void initState() {
  super.initState();
  fetchUserName();
}

Future<void> fetchUserName() async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists) {
        setState(() {
          userName = doc['name'];  
          isLoading = false;
        });
      }
    }
  } catch (e) {
    print('Error fetching user name: $e');
    setState(() {
      isLoading = false;
    });
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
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
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context),
                  const SizedBox(height: 20),
                  _buildSearchBar(),
                  const SizedBox(height: 20),
                  _buildFilterChips(),
                  const SizedBox(height: 20),
                  _buildRecommendedMatches(),
                  _buildDailyMatches(),
                  _buildInterestsSection(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Row(
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfileScreen()),
              );
            },
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color.fromARGB(255, 230, 59, 133),
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color.fromARGB(255, 222, 40, 134)
                        .withOpacity(0.2),
                    blurRadius: 8,
                    spreadRadius: 2,
                  )
                ],
              ),
              child: const CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.person,
                  size: 30,
                  color: Color.fromARGB(255, 230, 59, 133),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Welcome",
                style: GoogleFonts.nunito(color: const Color.fromARGB(255, 235, 5, 128), fontSize: 16),
              ),
              Text(
                userName  ?? " ",
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: const Color.fromARGB(255, 235, 5, 128),
                ),
              ),
            ],
          ),
        ],
      ),
      Badge(
        backgroundColor: const Color.fromARGB(255, 223, 38, 100),
        child: IconButton(
          icon: const Icon(Icons.notifications_none, size: 28, color: Color.fromARGB(255, 235, 5, 128)),
          onPressed: () {},
        ),
      ),
    ],
  );
}


  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              boxShadow:const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search for matches...',
                prefixIcon:const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                contentPadding:const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
        ),
       const SizedBox(width: 10),
        Container(
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 227, 53, 181),
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: const Color.fromARGB(255, 218, 47, 110).withOpacity(0.3),
                blurRadius: 6,
                offset:const Offset(0, 2),
              ),
            ],
          ),
          child: IconButton(
            icon:const Icon(Icons.tune, color: Colors.white),
            onPressed: () {},
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 40,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: ChoiceChip(
              label: Text(filters[index]),
              selected: _selectedFilter == index,
              selectedColor: const Color.fromARGB(255, 241, 53, 216),
              labelStyle: TextStyle(
                color: _selectedFilter == index ? Colors.white : Colors.black,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = selected ? index : 0;
                });
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecommendedMatches() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children:[
            Text("Recommended Matches", 
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.bold, 
                  fontSize: 18,
                  color:const Color.fromARGB(255, 73, 1, 1)
                )),
            TextButton(
              onPressed: () {},
              child:Row(
                children: [
                  Text("See All", 
                      style: GoogleFonts.nunito(color:const Color.fromARGB(255, 73, 1, 1))),
                 const Icon(Icons.arrow_forward_ios, 
                      size: 14, 
                      color: Color.fromARGB(255, 73, 1, 1)),
                ],
              ),
            ),
          ],
        ),
      const  SizedBox(height: 12),
        SizedBox(
          height: 220,
          child: ListView.separated(
            controller: _scrollController,
            scrollDirection: Axis.horizontal,
            itemCount: widget.matches.length,
            separatorBuilder: (_, __) => SizedBox(width: 16),
            itemBuilder: (context, index) {
              final match = widget.matches[index];
              return _buildMatchCard(match, index);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildMatchCard(Profile match, int index) {
    return GestureDetector(
      onTap: () {
          final currentProfile = profileList[index];
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => MatchDetailsScreen(
      profile: currentProfile,
        onLike: () {
          widget.onLike(currentProfile); // correctly pass it to parent
        },
      ),
          ),
        );
      },
      child: Container(
        width: 160,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: Colors.white,
          boxShadow:const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:const BorderRadius.vertical(top: Radius.circular(16)),
              child: Stack(
                children: [
                  Container(
                    height: 160,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(match.imagePath ?? ''),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding:const EdgeInsets.all(6),
                      decoration:const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black12,
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child:const Icon(
                        Icons.favorite_border,
                        color: Color.fromARGB(255, 219, 46, 132),
                        size: 20,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding:const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withOpacity(0.7),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Text(
                        "${match.name}, ${match.age}",
                        style:const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                     const Icon(Icons.location_on, size: 14, color: Colors.grey),
                    const  SizedBox(width: 4),
                      Text(
                        match.city ?? '',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                 const SizedBox(height: 4),
                  Text(
                    match.distance ?? '',
                    style:const TextStyle(
                      color: Color.fromARGB(255, 231, 45, 132),
                      fontSize: 12,
                      fontWeight: FontWeight.bold
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDailyMatches() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
       const SizedBox(height: 24),
        Text("Your Daily Matches", 
            style: GoogleFonts.nunito(
              fontWeight: FontWeight.bold, 
              fontSize: 18,
              color:const Color.fromARGB(255, 73, 1, 1)
            )),
      const  SizedBox(height: 12),
        Container(
          padding:const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            // gradient: LinearGradient(
            //   begin: Alignment.topLeft,
            //   end: Alignment.bottomRight,
            //   colors: [
            //     const Color.fromARGB(255, 219, 42, 119).withOpacity(0.1),
            //     const Color.fromARGB(255, 210, 37, 124).withOpacity(0.2),
            //   ],
            // ),
            boxShadow:const [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                 const Icon(Icons.star, color: const Color.fromARGB(255, 73, 1, 1)),
                 const SizedBox(width: 8),
                  Text("You have 5 new potential matches today!",
                      style: GoogleFonts.nunito(
                        color:const Color.fromARGB(255, 73, 1, 1),
                        fontWeight: FontWeight.bold
                      )),
                ],
              ),
             const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => MatchesScreen(matches: widget.matches),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 242, 239, 240),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  minimumSize:const Size(double.infinity, 40),
                ),
                child: Text("View Matches", 
                    style: GoogleFonts.nunito(color:const Color.fromARGB(255, 73, 1, 1),
                    fontSize: 16)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInterestsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
      const  SizedBox(height: 24),
        Text("Based on Your Interests", 
            style: GoogleFonts.nunito(
              fontWeight: FontWeight.bold, 
              fontSize: 18,
              color: const Color.fromARGB(255, 73, 1, 1)
            )),
       const SizedBox(height: 12),
        GridView.count(
          shrinkWrap: true,
          physics:const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          childAspectRatio: 3,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          children: [
            _buildInterestChip("Travel", Icons.airplanemode_active),
            _buildInterestChip("Music", Icons.music_note),
            _buildInterestChip("Photography", Icons.camera_alt),
            _buildInterestChip("Fitness", Icons.fitness_center),
            _buildInterestChip("Reading", Icons.menu_book),
            _buildInterestChip("Cooking", Icons.restaurant),
          ],
        ),
      ],
    );
  }

  Widget _buildInterestChip(String interest, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow:const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(color: const Color.fromARGB(255, 202, 30, 142).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: const Color.fromARGB(255, 73, 1, 1)),
const SizedBox(width: 6),
          Text(interest, 
              style:const TextStyle(
                color: Color.fromARGB(255, 73, 1, 1),
                fontWeight: FontWeight.bold
              )),
        ],
      ),
    );
  }
}