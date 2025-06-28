import 'package:flutter/material.dart';

class ProfileSearchScreen extends StatefulWidget {
  @override
  _ProfileSearchScreenState createState() => _ProfileSearchScreenState();
}

class _ProfileSearchScreenState extends State<ProfileSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<Map<String, String>> allProfiles = [
    {"name": "Aditi", "interest": "Travel", "image": "assets/image1.jpg"},
    {"name": "Riya", "interest": "Cooking", "image": "assets/image2.jpg"},
    {"name": "Sneha", "interest": "Photography", "image": "assets/image3.jpg"},
    {"name": "Megha", "interest": "Music", "image": "assets/image4.jpg"},
    {"name": "Tina", "interest": "Dancing", "image": "assets/image5.jpg"},
  ];
  List<Map<String, String>> filteredProfiles = [];

  @override
  void initState() {
    super.initState();
    filteredProfiles = List.from(allProfiles);
    _searchController.addListener(_filterProfiles);
  }

  void _filterProfiles() {
    String query = _searchController.text.toLowerCase();
    setState(() {
      filteredProfiles = allProfiles.where((profile) {
        return profile['name']!.toLowerCase().contains(query) ||
            profile['interest']!.toLowerCase().contains(query);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:const Text("Search Profiles"),
        backgroundColor: Color.fromARGB(255, 234, 136, 208),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search by name or interest...",
                prefixIcon:const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                filled: true,
                fillColor: Colors.pink[50],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredProfiles.length,
              itemBuilder: (context, index) {
                final profile = filteredProfiles[index];
                return ListTile(
                  leading: CircleAvatar(
                    backgroundImage: AssetImage(profile["image"]!),
                  ),
                  title: Text(profile["name"]!),
                  subtitle: Text("Interest: ${profile["interest"]}"),
                  onTap: () {
                    // Add future chat/profile view logic here
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
