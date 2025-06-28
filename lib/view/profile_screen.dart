import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:typed_data';

import 'package:intern_task/view/login_screen.dart';
import 'package:intern_task/view/setting_screen.dart';


class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final Color _primaryColor = Color.fromARGB(255, 218, 63, 125);
  final Color _accentColor = Color(0xFFE91E63);
  Uint8List? _profileImageBytes;
  String? _profileImageUrl;
  final ImagePicker _picker = ImagePicker();

  String? _name;

  String _location = "Pune, India";
  String _aboutMe = "Creative, ambitious and fun-loving person";
  String _occupation = "Software Developer";
  String _education = "Computer Science Graduate";
  String _interests = "Reading, Travel, Photography";

  bool _isLoading = true;





  @override
void initState() {
  super.initState();
  _fetchNameFromFirestore();
}

Future<void> _fetchNameFromFirestore() async {
  try {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      if (doc.exists && doc.data()!.containsKey('name')) {
        setState(() {
          _name = doc['name'];
          _isLoading = false;
        });
      } else {
        setState(() {
          _name = 'No Name Found';
          _isLoading = false;
        });
      }
    }
  } catch (e) {
    print("Error fetching name: $e");
    setState(() {
      _name = 'Error loading name';
      _isLoading = false;
    });
  }
}



  Future<void> _pickImage() async {
    try {
      final pickedFile = await _picker.pickImage(source: ImageSource.gallery);
      if (pickedFile != null) {
        if (kIsWeb) {
          final bytes = await pickedFile.readAsBytes();
          setState(() {
            _profileImageBytes = bytes;
            _profileImageUrl = null;
          });
        } else {
          setState(() {
            _profileImageUrl = pickedFile.path;
            _profileImageBytes = null;
          });
        }
      }
    } catch (e) {
      print("Error picking image: $e");
      ScaffoldMessenger.of(context).showSnackBar(
       const SnackBar(content: Text("Failed to pick image")),
      );
    }
  }

  Widget _buildProfileItem(IconData icon, String title, String subtitle) {
    return Container(
      margin:const EdgeInsets.symmetric(vertical: 8),
      padding:const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow:const [BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2))],
      ),
      child: Row(
        children: [
          Container(
            padding:const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: const Color.fromARGB(255, 235, 5, 128), size: 22),
          ),
         const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style:const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87)),
               const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileImage() {
    if (_profileImageBytes != null) {
      return CircleAvatar(radius: 50, backgroundImage: MemoryImage(_profileImageBytes!));
    } else if (_profileImageUrl != null) {
      return CircleAvatar(radius: 50, backgroundImage: FileImage(File(_profileImageUrl!)));
    } else {
      return CircleAvatar(
        radius: 50,
        backgroundColor: Colors.grey.shade300,
        child: Icon(Icons.person, size: 40, color: Colors.grey.shade700),
      );
    }
  }



  void _showEditProfileDialog() {
    final nameController = TextEditingController(text: _name);
    final locationController = TextEditingController(text: _location);
    final aboutMeController = TextEditingController(text: _aboutMe);
    final occupationController = TextEditingController(text: _occupation);
    final educationController = TextEditingController(text: _education);
    final interestsController = TextEditingController(text: _interests);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Edit Profile"),
          content: SingleChildScrollView(
            child: Column(
              children: [
                _buildTextField("Name", nameController),
                _buildTextField("Location", locationController),
                _buildTextField("About Me", aboutMeController),
                _buildTextField("Occupation", occupationController),
                _buildTextField("Education", educationController),
                _buildTextField("Interests", interestsController),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text("Cancel")),
            ElevatedButton(
                onPressed: () {
                  setState(() {
                    _name = nameController.text.trim();
                    _location = locationController.text.trim();
                    _aboutMe = aboutMeController.text.trim();
                    _occupation = occupationController.text.trim();
                    _education = educationController.text.trim();
                    _interests = interestsController.text.trim();
                  });
                  Navigator.of(context).pop();
                },
                child: Text("Save")),
          ],
        );
      },
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(labelText: label, border:const OutlineInputBorder()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  body: Container(
    decoration:const BoxDecoration(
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
        child: Column(
          children: [
            // Moved AppBar content
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  
                  Text(
                    "My Profile",
                    style: GoogleFonts.nunito(
                      fontWeight: FontWeight.bold,
                      fontSize: 28,
                      color: const Color.fromARGB(255, 235, 5, 128),
                    ),
                  ),
                 const Spacer(),
                  IconButton(
                    icon:const Icon(Icons.edit, color: Color.fromARGB(255, 235, 5, 128)),
                    onPressed: _showEditProfileDialog,
                  ),

 IconButton(
                    icon:const Icon(Icons.settings, color: Color.fromARGB(255, 235, 5, 128)),
                    onPressed: (){
                      Navigator.push(context, MaterialPageRoute(builder: (context)=> SettingsScreen()));
                    },
                  ),

                  IconButton(
                    icon: const Icon(Icons.logout, color:Color.fromARGB(255, 235, 5, 128)),
                    onPressed: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) =>const LoginScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),

            // Profile header
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [_accentColor, _primaryColor]),
                        ),
                        child: _buildProfileImage(),
                      ),
                      GestureDetector(
                        onTap: _pickImage,
                        child: Container(
                          padding:const EdgeInsets.all(8),
                          decoration:const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 6)],
                          ),
                          child:const Icon(Icons.camera_alt, color: Color.fromARGB(255, 73, 1, 1), size: 20),
                        ),
                      ),
                    ],
                  ),
                 const SizedBox(height: 12),
                  Text(
                    _name ?? "",
                    style: GoogleFonts.nunito(fontSize: 24, fontWeight: FontWeight.bold, color: const Color.fromARGB(255, 73, 1, 1)),
                  ),
                const  SizedBox(height: 4),
                  Text(
                    _location,
                    style:const TextStyle(color: const Color.fromARGB(255, 73, 1, 1), fontSize: 16),
                  ),
                ],
              ),
            ),

            // Profile details
            Padding(
              padding:const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildProfileItem(Icons.person, "About Me", _aboutMe),
                  _buildProfileItem(Icons.work, "Occupation", _occupation),
                  _buildProfileItem(Icons.school, "Education", _education),
                  _buildProfileItem(Icons.favorite, "Interests", _interests),
                  _buildProfileItem(Icons.location_on, "Location", _location),
                 const SizedBox(height: 24),


                 
                  ElevatedButton(
                    onPressed: _showEditProfileDialog,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:  const Color.fromARGB(255, 250, 247, 249),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      minimumSize:const Size(double.infinity, 50),
                      padding:const EdgeInsets.symmetric(vertical: 14),
                    ),

                    child: Text(
                      "Edit Profile",
                      style: GoogleFonts.quicksand(fontSize: 18, fontWeight: FontWeight.w600, color: Color.fromARGB(255, 73, 1, 1),
                    ),
                  ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  ),
);

  }
}
