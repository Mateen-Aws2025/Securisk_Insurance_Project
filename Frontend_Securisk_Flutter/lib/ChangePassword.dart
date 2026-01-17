import 'dart:convert';
// import 'dart:developer';
// import 'dart:io';
// import 'package:flutter/gestures.dart';
import 'package:bootstrap_grid/bootstrap_grid.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart';
import 'package:loginapp/Colours.dart';
import 'package:loginapp/Service.dart';
import 'package:loginapp/SideBarComponents/AppBar.dart';

class ResetPassword extends StatefulWidget {
  ResetPassword({super.key});

  @override
  State<ResetPassword> createState() => _ResetPasswordState();
}

class _ResetPasswordState extends State<ResetPassword> {
  // late TextEditingController _controller;
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  bool _isObsecure = true;
  bool _isObsecureNewPassword = true;
  bool _isObsecureConfirmPassword = true;
  bool isButtonEnabled = false;

  void dispose() {
    passwordController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  void _checkButtonStatus(String value) {
    setState(() {
      isButtonEnabled = passwordController.text.isNotEmpty &&
          newPasswordController.text.isNotEmpty &&
          confirmPasswordController.text.isNotEmpty;
    });
  }

  @override
  void initState() {
    super.initState();
    // _controller = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context as BuildContext).size.height;
    double screenWidth = MediaQuery.of(context as BuildContext).size.width;
    return Scaffold(
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(screenHeight * 0.1),
        child: AppBarExample(),
      ),
      body: Container(
        height: screenHeight * 0.9,
        width: screenWidth * 0.9,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5.0),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: const Color.fromARGB(255, 128, 126, 126),
              offset: Offset(0.0, 1.0), //(x,y)
              blurRadius: 6.0,
            ),
          ],
        ),
        child: BootstrapRow(
          children: [
            BootstrapCol(
              lg: 12,
              xl: 12,
              md: 12,
              xs: 12,
              child: BootstrapRow(
                children: [
                  BootstrapCol(
                    lg: 4,
                    xl: 4,
                    md: 6,
                    xs: 10,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        "Update Password",
                        style: GoogleFonts.poppins(
                            color: SecureRiskColours.Button_Color,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            BootstrapCol(
              child: BootstrapRow(
                children: [
                  BootstrapCol(
                    lg: 4,
                    xl: 4,
                    md: 6,
                    xs: 10,
                    child: TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                              color: SecureRiskColours
                                  .Button_Color), // Change the color as needed
                        ),
                        border: OutlineInputBorder(),
                        hintText: 'Enter password',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            BootstrapCol(
              child: BootstrapRow(
                children: [
                  BootstrapCol(
                    lg: 4,
                    xl: 4,
                    md: 6,
                    xs: 10,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10.0, bottom: 10.0),
                      child: TextField(
                        controller: newPasswordController,
                        obscureText: true,
                        decoration: InputDecoration(
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                                color: SecureRiskColours
                                    .Button_Color), // Change the color as needed
                          ),
                          border: OutlineInputBorder(),
                          hintText: 'Enter password',
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            BootstrapCol(
              child: BootstrapRow(
                children: [
                  BootstrapCol(
                    lg: 4,
                    xl: 4,
                    md: 6,
                    xs: 10,
                    child: TextField(
                      controller: confirmPasswordController,
                      obscureText: true,
                      decoration: InputDecoration(
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                              color: SecureRiskColours
                                  .Button_Color), // Change the color as needed
                        ),
                        border: OutlineInputBorder(),
                        hintText: 'Enter password',
                      ),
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

  login(String passwordController, newPasswordController,
      confirmPasswordController) async {
    try {
      final Map<String, String> bodyParams = {
        'password': passwordController,
        'newPassword': newPasswordController,
        'confirmPassword': confirmPasswordController
      };

      var headers = await ApiServices.getHeaders();
      Response response = await put(
          Uri.parse(ApiServices.baseUrl + ApiServices.reset_Password),
          headers: headers,
          body: jsonEncode(bodyParams));
      if (response.statusCode == 200) {
        //ignore: use_build_context_synchronously
        Navigator.pushNamed(
          context,
          '/login_page',
        );
      } else {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Login Failed'),
              content: Text('Invalid email or password.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('OK'),
                ),
              ],
            );
          },
        );
      }
    } catch (e) {
      // ignore: avoid_print
      (e.toString());
    }
  }
}
