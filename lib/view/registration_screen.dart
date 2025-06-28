import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'login_screen.dart';
import 'details_info_page.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({Key? key}) : super(key: key);

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

final LinearGradient primaryGradient = const LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [
     Color.fromARGB(255, 246, 243, 243),
                Color.fromARGB(255, 234, 17, 74),
  ],
);



  DateTime? _selectedDate;
  String? _selectedGender;
  bool _autoValidate = false;
  bool _isLoading = false;



  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _register() async {
  setState(() {
    _autoValidate = true;
  });

  if (!_formKey.currentState!.validate()) return;

  if (_selectedDate == null) {
    _showMessage('Please select your date of birth');
    return;
  }
  if (_selectedGender == null) {
    _showMessage('Please select your gender');
    return;
  }

  setState(() {
    _isLoading = true;
  });

  try {
    print('Creating user...');
    UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: _emailController.text.trim(),
      password: _passwordController.text.trim(),
    );
    print('User created: ${userCredential.user!.uid}');

    print('Saving user data to Firestore...');
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userCredential.user!.uid)
        .set({
      'uid': userCredential.user!.uid,
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
      'dob': _selectedDate!.toIso8601String(),
      'gender': _selectedGender,
      'createdAt': FieldValue.serverTimestamp(),
    });
    print('User data saved.');

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
    );
  } on FirebaseAuthException catch (e) {
    _showMessage(e.message ?? 'Registration failed');
  } catch (e) {
    _showMessage('Something went wrong. Try again.');
  } finally {
    setState(() {
      _isLoading = false;
    });
  }
}


  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  String? _validateName(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your name';
    return null;
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return 'Please enter your email';
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Please enter a password';
    if (value.length < 6) return 'Password must be at least 6 characters';
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if (value == null || value.isEmpty) return 'Please confirm your password';
    if (value != _passwordController.text) return 'Passwords do not match';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body:Container(
  decoration: BoxDecoration(
    gradient: primaryGradient,
  ), 
      
      child:Stack(
        children: [
          _buildRegistrationForm(),
          if (_isLoading)
            const Center(child: CircularProgressIndicator(color: Colors.white)),
        ],
      ),
      )
    );
  }

  Widget _buildRegistrationForm() {
    return Container(
      // decoration: const BoxDecoration(
      //   gradient: LinearGradient(
      //     colors: [Color(0xFFE91E63), Color(0xFFFF4081)],
      //     begin: Alignment.topCenter,
      //     end: Alignment.bottomCenter,
      //   ),
      // ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 40),
              Text(
                'Create Account',
                style:GoogleFonts.pacifico (
                  textStyle : const TextStyle(
                  fontSize: 32,
                  color: const Color.fromARGB(255, 235, 5, 128),
                  fontWeight: FontWeight.bold,
                ),
                )
              ),
              const SizedBox(height: 8),

                Text(
                  'Find Your Perfect Match Today',
                  style: GoogleFonts.quicksand(
                    textStyle: const TextStyle(
                      fontSize: 22,
                      color: Color.fromARGB(255, 88, 1, 21),
                      fontStyle: FontStyle.italic,
                      letterSpacing: 1,
                    ),
                  ),
                ),
              const SizedBox(height: 30),
              Flexible(
                child: Container(
                  // padding: const EdgeInsets.all(25),
                  // decoration: const BoxDecoration(
                  //   color: Colors.white,
                  //   borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                  // ),
                  child: SingleChildScrollView(
                    child: Form(
                      key: _formKey,
                      autovalidateMode: _autoValidate
                          ? AutovalidateMode.always
                          : AutovalidateMode.disabled,
                      child: Column(
                        
                        children: [
                          _buildTextField(
                            controller: _nameController,
                            label: 'Full Name',
                            icon: Icons.person,
                            validator: _validateName,
                          ),
                          const SizedBox(height: 15),
                          _buildTextField(
                            controller: _emailController,
                            label: 'Email',
                            icon: Icons.email,
                            validator: _validateEmail,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 15),
                          _buildDatePicker(context),
                          const SizedBox(height: 15),
                          _buildGenderDropdown(),
                          const SizedBox(height: 15),
                          _buildPasswordField(
                            controller: _passwordController,
                            label: 'Password',
                            icon: Icons.lock,
                            obscure: _obscurePassword,
                            toggleVisibility: () =>
                                setState(() => _obscurePassword = !_obscurePassword),
                            validator: _validatePassword,
                          ),
                          const SizedBox(height: 15),
                          _buildPasswordField(
                            controller: _confirmPasswordController,
                            label: 'Confirm Password',
                            icon: Icons.lock_outline,
                            obscure: _obscureConfirmPassword,
                            toggleVisibility: () => setState(
                                () => _obscureConfirmPassword = !_obscureConfirmPassword),
                            validator: _validateConfirmPassword,
                          ),
                          const SizedBox(height: 25),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color.fromARGB(255, 233, 231, 232),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              onPressed: _isLoading ? null : _register,
                              //onPressed: _register,
                              child: Text(
                  'Sign Up',
                  style: GoogleFonts.quicksand(
                    textStyle: const TextStyle(
                      fontSize: 22,
                      color: Color.fromARGB(255, 73, 1, 1),
                      fontStyle: FontStyle.italic,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                            ),
                          ),
                          const SizedBox(height: 15),
                          TextButton(
                            onPressed: () {
                              Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(builder: (_) => LoginScreen()),
                              );
                            },
                            child: const Text(
                              'Already have an account? Log in',
                              style: TextStyle(color: Color.fromARGB(255, 73, 1, 1)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      style: TextStyle(color: Color.fromARGB(255, 73, 1, 1)),
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color:Color.fromARGB(255, 73, 1, 1)),
        prefixIcon: Icon(icon, color: const Color.fromARGB(255, 73, 1, 1)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }

  Widget _buildDatePicker(BuildContext context) {
    return InkWell(
      onTap: () => _selectDate(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Date of Birth',
           labelStyle: const TextStyle(color: Color.fromARGB(255, 73, 1, 1)),
          prefixIcon: const Icon(Icons.cake, color: Color.fromARGB(255, 73, 1, 1)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedDate == null
                  ? 'Select your birth date'
                  : '${_selectedDate!.day}/${_selectedDate!.month}/${_selectedDate!.year}',
              style: TextStyle(
                color: _selectedDate == null ? const Color.fromARGB(255, 73, 1, 1) : Color.fromARGB(255, 73, 1, 1),
              ),
            ),
            const Icon(Icons.calendar_today, size: 20,
            color: Color.fromARGB(255, 73, 1, 1)),
          ],
        ),
      ),
    );
  }

  Widget _buildGenderDropdown() {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: 'Gender',
        labelStyle: const TextStyle(color: Color.fromARGB(255, 73, 1, 1)),
        
        prefixIcon: const Icon(Icons.people, color: Color.fromARGB(255, 73, 1, 1)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
      value: _selectedGender,
      dropdownColor: const Color.fromARGB(221, 230, 135, 135),
       style: TextStyle(color: Color.fromARGB(255, 58, 1, 1)),
      items: ['Male', 'Female', 'Other'].map((value) {
        return DropdownMenuItem<String>(
          value: value,
          child: Text(value),
        );
      }).toList(),
      onChanged: (newValue) => setState(() => _selectedGender = newValue),
      validator: (value) =>
          value == null ? 'Please select your gender' : null,
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool obscure,
    required VoidCallback toggleVisibility,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
       style: TextStyle(color: Color.fromARGB(255, 73, 1, 1)),
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color.fromARGB(255, 73, 1, 1)),
        prefixIcon: Icon(icon, color: const Color.fromARGB(255, 73, 1, 1)),
        suffixIcon: IconButton(
          icon: Icon(
            obscure ? Icons.visibility_off : Icons.visibility,
            color:const Color.fromARGB(255, 73, 1, 1),
          ),
          onPressed: toggleVisibility,
        ),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
      ),
    );
  }
}
