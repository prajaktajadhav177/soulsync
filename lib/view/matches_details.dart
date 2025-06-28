import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../model/profileModel.dart';
import 'message_page.dart';

List<Profile> likedProfilesList = [];

class MatchDetailsScreen extends StatefulWidget {
  final Profile profile;
    final VoidCallback? onLike;

  const MatchDetailsScreen({
    required this.profile,
     this.onLike,
    Key? key,
  }) : super(key: key);

  @override
  State<MatchDetailsScreen> createState() => _MatchDetailsScreenState();
}

class _MatchDetailsScreenState extends State<MatchDetailsScreen> {
  bool isLiked = false;

  Widget _infoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.pinkAccent, size: 22),
          const SizedBox(width: 12),
          Text("$label:", style: GoogleFonts.nunito(fontWeight: FontWeight.w700)),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: GoogleFonts.quicksand(color: Colors.grey[800], height: 1.4))),
        ],
      ),
    );
  }

  @override
void initState() {
  super.initState();
  isLiked = likedProfilesList.contains(widget.profile);
}


  void toggleLike() {
    setState(() => isLiked = !isLiked);
    if (isLiked && !likedProfilesList.contains(widget.profile)) {
      likedProfilesList.add(widget.profile);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${widget.profile.name} added to liked list')),
      );
    } else if (!isLiked) {
      likedProfilesList.remove(widget.profile);
    }
  }

  void _handleSwipeDismiss() {
    Navigator.of(context).pop();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Not Interested"),
        backgroundColor: Colors.grey,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;

    return Dismissible(
      key: const ValueKey("MatchDetailSwipe"),
      direction: DismissDirection.startToEnd,
      onDismissed: (_) => _handleSwipeDismiss(),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 24),
        color: Colors.red.shade100,
        child: const Icon(Icons.close, color: Colors.black87, size: 30),
      ),
      child: Scaffold(
        extendBodyBehindAppBar: true,
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          iconTheme: const IconThemeData(color: Colors.white),
          actions: [
            IconButton(
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                child: Icon(
                  isLiked ? Icons.favorite : Icons.favorite_border,
                  color: Colors.pinkAccent,
                  key: ValueKey<bool>(isLiked),
                ),
              ),
              onPressed: toggleLike,
            ),
          ],
        ),
        body: Column(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(32),
                    bottomRight: Radius.circular(32),
                  ),
                  child: Container(
                    height: 360,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: AssetImage(profile.imagePath),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                Container(
                  height: 360,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                    gradient: LinearGradient(
                      colors: [Colors.black.withOpacity(0.5), Colors.transparent],
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                    ),
                  ),
                ),
                Positioned(
                  bottom: 30,
                  left: 24,
                  child: Text(
                    profile.name,
                    style: GoogleFonts.nunito(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: const [Shadow(blurRadius: 10, color: Colors.black)],
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                  boxShadow: [
                    BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, -2)),
                  ],
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("${profile.age} years old • ${profile.city}",
                          style: GoogleFonts.quicksand(fontSize: 16, color: Colors.grey[700])),
                      const SizedBox(height: 16),
                      Text("About", style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text(profile.bio,
                          style: GoogleFonts.quicksand(fontSize: 16, height: 1.5, color: Colors.black87)),
                      const SizedBox(height: 20),
                      const Divider(),
                      Text("Personal Info", style: GoogleFonts.nunito(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      _infoRow(Icons.school, "Education", profile.education),
                      _infoRow(Icons.work, "Occupation", profile.occupation),
                      _infoRow(Icons.account_balance, "Religion", profile.religion),
                      _infoRow(Icons.favorite, "Hobbies", profile.hobbies),
                      _infoRow(Icons.star, "Interests", profile.interests),
                      _infoRow(Icons.nature_people, "Lifestyle", profile.lifestyle),
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: (){
                             if (widget.onLike != null) {
      widget.onLike!(); // safely call the callback
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Interest sent to ${widget.profile.name}')),
    );
                            },
                            style: ElevatedButton.styleFrom(
                              elevation: 5,
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              backgroundColor: Colors.pinkAccent,
                            ),
                            icon: Icon(isLiked ? Icons.favorite : Icons.favorite_border),
                            label: Text(isLiked ? "Liked" : "Like Profile",
                            style: GoogleFonts.nunito(
                              textStyle: TextStyle(
                                color: Colors.white
                              )
                            )),
                          ),
                          OutlinedButton.icon(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => MessagePage()),
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Colors.pinkAccent),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                            ),
                            icon: const Icon(Icons.chat_bubble_outline, color: Colors.pinkAccent),
                            label: Text("Chat Now", style: GoogleFonts.nunito(color: Colors.pinkAccent)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
