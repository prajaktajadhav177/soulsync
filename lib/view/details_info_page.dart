import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dashboard.dart';

class DetailsInfoScreen extends StatefulWidget {
  @override
  State<DetailsInfoScreen> createState() => _DetailsInfoScreenState();
}

class _DetailsInfoScreenState extends State<DetailsInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  String? religion;
  bool willingToMarryOtherCaste = false;
  String? highestEducation;
  String? employedIn;
  String? occupation;
  String? annualIncome;
  String? workLocation;

  final casteController = TextEditingController();
  final stateController = TextEditingController();
  final aboutController = TextEditingController();

  @override
  void dispose() {
    casteController.dispose();
    stateController.dispose();
    aboutController.dispose();
    super.dispose();
  }

  void showSuccessDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.thumb_up, color: Color(0xFFE91E63), size: 32),
            SizedBox(width: 10),
            Text("Success", style: TextStyle(color: Color(0xFFE91E63))),
          ],
        ),
        content: Text("Your profile details have been updated successfully."),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => Dashboard()));
            },
            child: Text("OK", style: TextStyle(color: Color(0xFFE91E63))),
          ),
        ],
      ),
    );
  }

  Widget dropdownInput({
    required String label,
    required IconData icon,
    required List<String> options,
    required Function(String?) onChanged,
    String? value,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color.fromARGB(255, 73, 1, 1)),
          prefixIcon: Icon(icon, color: const Color.fromARGB(255, 73, 1, 1)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: Color.fromARGB(255, 208, 18, 82)),
          ),
        ),
        validator: (value) => value == null || value.isEmpty ? "Please select $label" : null,
        items: options.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget customInput(String label, IconData icon, TextEditingController controller) {
    return Padding(
      padding: EdgeInsets.only(bottom: 20),
      child: TextFormField(
        controller: controller,
        validator: (value) => value == null || value.trim().isEmpty ? "Please enter $label" : null,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Color.fromARGB(255, 73, 1, 1)),
          prefixIcon: Icon(icon, color: const Color.fromARGB(255, 73, 1, 1)),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide(color: const Color.fromARGB(255, 73, 1, 1)),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Color.fromARGB(255, 246, 243, 243), Color.fromARGB(255, 234, 17, 74)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              children: [
                Center(
                  child: Text(
                    "Complete Your Profile",
                    style: GoogleFonts.pacifico(
                      fontSize: 28,
                      color: const Color.fromARGB(255, 235, 5, 128),
                    ),
                  ),
                ),
                SizedBox(height: 25),
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  child: Padding(
                    padding: EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        dropdownInput(
                          label: "Religion",
                          icon: Icons.people_outline,
                          
                          options: ["Hindu", "Muslim", "Christian", "Sikh", "Other"],
                          value: religion,
                          onChanged: (val) => setState(() => religion = val),
                        ),
                        CheckboxListTile(
                          value: willingToMarryOtherCaste,
                          onChanged: (val) => setState(() => willingToMarryOtherCaste = val!),
                          title: Text("Willing to marry from other caste"),
                          activeColor: const Color.fromARGB(255, 73, 1, 1),
                          contentPadding: EdgeInsets.zero,
                        ),
                        customInput("Caste", Icons.home_work_outlined, casteController),
                        dropdownInput(
                          label: "Highest Education",
                          icon: Icons.school_outlined,
                          options: ["High School", "Graduate", "Post Graduate", "PhD"],
                          value: highestEducation,
                          onChanged: (val) => setState(() => highestEducation = val),
                        ),
                        dropdownInput(
                          label: "Employed In",
                          icon: Icons.work_outline,
                          options: ["Private", "Government", "Business", "Self-employed"],
                          value: employedIn,
                          onChanged: (val) => setState(() => employedIn = val),
                        ),
                        dropdownInput(
                          label: "Occupation",
                          icon: Icons.work_outline,
                          options: ["Software", "Doctor", "Engineer", "Teacher", "Other"],
                          value: occupation,
                          onChanged: (val) => setState(() => occupation = val),
                        ),
                        dropdownInput(
                          label: "Annual Income",
                          icon: Icons.attach_money_outlined,
                          options: ["<1L", "1-5L", "5-10L", "10-20L", ">20L"],
                          value: annualIncome,
                          onChanged: (val) => setState(() => annualIncome = val),
                        ),
                        dropdownInput(
                          label: "Work Location",
                          icon: Icons.location_on_outlined,
                          options: ["Mumbai", "Delhi", "Bangalore", "Other"],
                          value: workLocation,
                          onChanged: (val) => setState(() => workLocation = val),
                        ),
                        customInput("State", Icons.location_city_outlined, stateController),
                        SizedBox(height: 20),
                        Text(
                          "About Yourself",
                          style: GoogleFonts.quicksand(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color.fromARGB(255, 73, 1, 1),
                          ),
                        ),
                        SizedBox(height: 10),
                        TextFormField(
                          controller: aboutController,
                          maxLines: 5,
                          validator: (value) => value == null || value.trim().isEmpty
                              ? "Please tell us about yourself"
                              : null,
                          decoration: InputDecoration(
                            hintText: "Tell us about yourself...",
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide: BorderSide(color: Color(0xFFE91E63)),
                            ),
                          ),
                        ),
                        SizedBox(height: 25),
                        Text(
                          "Upload Photos",
                          style: GoogleFonts.quicksand(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color.fromARGB(255, 73, 1, 1),
                          ),
                        ),
                        SizedBox(height: 15),
                        Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey.shade300),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.cloud_upload_outlined, size: 50, color: const Color.fromARGB(255, 73, 1, 1)),
                              SizedBox(height: 12),
                              Text("Drag & drop photos here", style: TextStyle(color: const Color.fromARGB(255, 78, 77, 77))),
                              SizedBox(height: 12),
                              Center(
                                child: ElevatedButton(
                                  onPressed: () {},
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Color.fromARGB(255, 246, 243, 244),
                                    shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(15)),
                                    padding: EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                                  ),
                                  child: Text("Browse Files",
                                      style: GoogleFonts.quicksand(
                                          color: const Color.fromARGB(255, 73, 1, 1), fontSize: 18)),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 30),
                        Align(
                          alignment: Alignment.centerRight,
                          child: ElevatedButton(
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                showSuccessDialog();
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Color.fromARGB(255, 248, 245, 246),
                              padding: EdgeInsets.symmetric(horizontal: 35, vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15)),
                            ),
                            child: Text(
                              "SAVE DETAILS",
                              style: GoogleFonts.quicksand(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: const Color.fromARGB(255, 235, 5, 128)),
                            ),
                          ),
                        ),
                      ],
                    ),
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
