import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({Key? key}) : super(key: key);

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  String role = 'Candidate';
  String name = '';
  String email = '';
  String phone = '';
  String password = '';
  bool loading = false;

  final String registerUrl =
      "https://api-rigworlds.nearbydoctors.in/api/web/register";

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    setState(() => loading = true);

    try {
      final response = await http.post(
        Uri.parse(registerUrl),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email.trim(),
          "name": name.trim(),
          "phone": phone.trim(),
          "password": password.trim(),
        }),
      );

      final data = jsonDecode(response.body);
      print("REGISTER RESPONSE: $data");

      if (!mounted) return;
      if (response.statusCode == 200 &&
          (data["success"] == true || data["status"] == true)) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Registration Successful")),
        );

        Navigator.pop(context); // back to login
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(data["message"] ?? "Registration failed")),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }

    setState(() => loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Register')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // ROLE SELECTOR
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Register as',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    ToggleButtons(
                      isSelected: [role == 'Candidate', role == 'Employer'],
                      onPressed: (i) {
                        setState(() {
                          role = i == 0 ? 'Candidate' : 'Employer';
                        });
                      },
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('Candidate'),
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 12),
                          child: Text('Employer'),
                        ),
                      ],
                    )
                  ],
                ),
                SizedBox(height: 16),

                // FULL NAME
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (v) => name = v ?? '',
                  validator: (v) =>
                  v!.isEmpty ? "Please enter your name" : null,
                ),
                SizedBox(height: 12),

                // EMAIL
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (v) => email = v ?? '',
                  validator: (v) =>
                  v!.isEmpty ? "Please enter your email" : null,
                ),
                SizedBox(height: 12),

                // PHONE
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Mobile',
                    prefixIcon: Icon(Icons.phone),
                    border: OutlineInputBorder(),
                  ),
                  onSaved: (v) => phone = v ?? '',
                  validator: (v) =>
                  v!.isEmpty ? "Please enter mobile number" : null,
                ),
                SizedBox(height: 12),

                // PASSWORD
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  onSaved: (v) => password = v ?? '',
                  validator: (v) =>
                  v!.length < 6 ? "Min 6 characters required" : null,
                ),
                SizedBox(height: 20),

                // REGISTER BUTTON
                loading
                    ? CircularProgressIndicator()
                    : ElevatedButton(
                  onPressed: register,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text('Register'),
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
