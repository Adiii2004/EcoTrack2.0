import 'login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';

class ForgotPassword extends StatefulWidget {
  const ForgotPassword({super.key});

  @override
  State<ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<ForgotPassword> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            width: MediaQuery.of(context).size.width,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromRGBO(232, 245, 233, 1),
                  Color.fromRGBO(165, 214, 167, 1.0),
                ],
              ),
            ),

            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 110),
                  child: Container(
                    height: 110,
                    width: 110,
                    padding: EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 5,
                          color: Colors.grey,
                          offset: Offset(1.5, 1),
                        ),
                      ],
                    ),
                    child: SvgPicture.asset("assets/svg/AppLogo.svg"),
                  ),
                ),

                const SizedBox(height: 30),
                Text(
                  "EcoTrack AI",
                  style: GoogleFonts.inter(
                    fontSize: 35,
                    fontWeight: FontWeight.w700,
                    color: Color.fromRGBO(16, 109, 78, 1),
                  ),
                ),
                const SizedBox(height: 5),

                Text(
                  "Forgot Password",
                  style: GoogleFonts.inter(
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),

                const SizedBox(height: 10),

                Padding(
                  padding: const EdgeInsets.only(left: 50, right: 40),
                  child: SizedBox(
                    child: Text(
                      "Enter your registered email to reset password",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: const Color.fromARGB(255, 52, 51, 51),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 35),

                Padding(
                  padding: const EdgeInsets.only(left: 30, right: 30),
                  child: Container(
                    padding: EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 7,
                          color: const Color.fromARGB(182, 42, 41, 41),
                          offset: Offset(2, 4),
                          spreadRadius: 0.1,
                        ),
                      ],
                    ),

                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              height: 70,
                              width: 4,
                              color: Colors.blueAccent,
                            ),

                            // const SizedBox(width: 10),
                            Container(
                              height: 70,
                              width: 295,
                              decoration: BoxDecoration(
                                color: const Color.fromARGB(255, 235, 243, 250),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.only(
                                  left: 20,
                                  right: 10,
                                  top: 13,
                                ),
                                child: Text(
                                  "We will send you a password reset link on your email.",
                                  style: TextStyle(
                                    color: const Color.fromARGB(
                                      255,
                                      80,
                                      87,
                                      220,
                                    ),
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    height: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 25),

                        TextField(
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            hintText: "Email Address",
                            prefixIcon: Icon(Icons.email, color: Colors.grey),
                            hintStyle: GoogleFonts.inter(
                              fontSize: 17,
                              fontWeight: FontWeight.w500,
                              color: Colors.grey,
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        GestureDetector(
                          onTap: () {},
                          child: Container(
                            height: 55,
                            width: 330,
                            decoration: BoxDecoration(
                              color: Color.fromRGBO(16, 109, 78, 1),
                              borderRadius: BorderRadius.circular(10),
                            ),

                            child: Center(
                              child: Text(
                                "Send Reset Link",
                                style: GoogleFonts.inter(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 60),
                              child: GestureDetector(
                                onTap: () {},
                                child: Icon(Icons.arrow_back),
                              ),
                            ),

                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => LoginScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                "Back To Login",
                                style: TextStyle(
                                  fontSize: 17,
                                  color: Color.fromRGBO(16, 109, 78, 1),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
