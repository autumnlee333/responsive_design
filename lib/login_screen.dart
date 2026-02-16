import 'package:flutter/material.dart';
import 'package:responsive_design/auth_service.dart';
import 'package:responsive_design/profile_card.dart';
import 'package:responsive_design/account_screen.dart';

class LoginScreen extends StatefulWidget {
  final String? errorMessage; 
  const LoginScreen({super.key, this.errorMessage});
  

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _passHidden = true;

  // there could be multiple forms, This assigns a unique
  // key to each form. Also, it calls the validator function
  // for each field in the form

  final _formKey = GlobalKey<FormState>();

  // an object used for extracting data from fields
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false; // spinning circle feedback
  final _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(24),
          child: Form(
            key: _formKey, // ID for a particular form
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (widget.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: Text(
                      widget.errorMessage!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                _header(),
                const SizedBox(height: 40),
                _username(),
                const SizedBox(height: 20),
                _password(),
                const SizedBox(height: 20),
                // if isloading true, show spinning circle
                _isLoading ? const CircularProgressIndicator() : _loginButton(),
                const SizedBox(height: 20),
                _signupButton(),
              ],
            ),
          ),
        ),
      ),
    );
  } // build

  Widget _password() {
    return TextFormField(
      controller: _passwordController,
      obscureText: _passHidden,
      decoration: InputDecoration(
        labelText: 'Password',
        border: const OutlineInputBorder(),
        prefixIcon: Icon(Icons.lock),
        suffixIcon: IconButton(
          icon: Icon(_passHidden ? Icons.visibility_off : Icons.visibility),
          onPressed: () {
            // need setState to call the build methods
            setState(() {
              _passHidden = !_passHidden;
            });
          },
        ),
      ),
      validator: _validatePassword,
    );
  }

    String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Please enter a password";
    }

    // Individual checks for better user feedback
    bool hasUppercase = value.contains(RegExp(r'[A-Z]'));
    bool hasLowercase = value.contains(RegExp(r'[a-z]'));
    bool hasDigits = value.contains(RegExp(r'[0-9]'));
    bool hasSpecialCharacters = value.contains(RegExp(r'[\W_]'));
    bool hasMinLength = value.length >= 8;

    if (!hasMinLength) return "Password must be at least 8 characters";
    if (!hasUppercase) return "Add at least one uppercase letter (A-Z)";
    if (!hasLowercase) return "Add at least one lowercase letter (a-z)";
    if (!hasDigits) return "Add at least one number (0-9)";
    if (!hasSpecialCharacters) return "Add at least one symbol (@, #, \$, etc.)";

    return null; // Return null if all checks pass
  }

  void _submitLogin() async {
    // ! there will be a value for current state
    if (!_formKey.currentState!.validate()) return;

    // start spinning progress indicator
    setState(() => _isLoading = true);

    final email = _usernameController.text;
    final password = _passwordController.text;

    try {
      await _authService.signIn(email: email, password: password);

      // from the inherited State class we can check
      // to make sure the signing in widget is still on the screen

      if (!mounted) return; //TODO signOut

      // if success go back to profile card
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const ProfileCard()),
      );
    } catch (e) {
      if (!mounted) return; //TODO error popup(Toast)

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        // stop the spinning widget
        setState(() => _isLoading = false);
      }
    }
  } // submit login

 
  //sign up button
  Widget _signupButton() {
    return ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CreateAccountScreen()),
        );
      },
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 18),
      ),
      child: const Text('Create Account'),
    );
  }

  // login button
  Widget _loginButton() {
    return ElevatedButton(
      onPressed: _submitLogin,
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(vertical: 16),
        textStyle: const TextStyle(fontSize: 18),
      ),
      child: const Text('Login'),
    );
  }

  Widget _username() {
    return TextFormField(
      controller: _usernameController,
      decoration: const InputDecoration(
        labelText: 'Username:',
        border: OutlineInputBorder(),
        prefixIcon: Icon(Icons.person_4),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter your username';
        }
        return null;
      }, // TODO
    );
  }

  // header
  Widget _header() {
    return const Text(
      'Welcome Back',
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: Colors.blue,
      ),
      textAlign: TextAlign.center,
    );
  }
}
