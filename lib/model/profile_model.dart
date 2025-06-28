class Profile {
  final String name;
  final String imagePath;
  final String age;
  final String city;
  final String bio;
  final String distance;
  final String interests;

  final String education;
  final String occupation;
  final String religion;
  final String hobbies;
  final String lifestyle;

  Profile({
    required this.name,
    required this.imagePath,
    required this.age,
    required this.city,
    required this.bio,
    required this.distance,
    required this.interests,
    this.education = "Bachelor's in Computer Science",
    this.occupation = "Software Engineer",
    this.religion = "Hindu",
    this.hobbies = "Reading, Traveling, Music",
    this.lifestyle = "Non-smoker, Occasional drinker",
  });
}
