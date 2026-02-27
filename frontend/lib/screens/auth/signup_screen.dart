import 'package:flutter/material.dart';
import 'package:SeeView/core/constants.dart';
import 'package:SeeView/controller/auth_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';
import 'package:fluttertoast/fluttertoast.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.invalidate(authControllerProvider));
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    // Listen for auth state changes (success / error)
    ref.listen(authControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (isRegistered) {
          if (isRegistered == true) {
            Fluttertoast.showToast(
              msg: "Account created successfully!",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.TOP_RIGHT,
              timeInSecForIosWeb: 5,
              backgroundColor: Colors.green,
              webBgColor: '#56ab2f',
              textColor: Colors.white,
              fontSize: 16.0,
              webShowClose: true,
            );
            context.go('/app/welcome');
          }
        },
        error: (err, _) {
          Fluttertoast.showToast(
            msg: err.toString(),
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.TOP_RIGHT,
            timeInSecForIosWeb: 5,
            backgroundColor: Colors.red,
            webBgColor: '#cb2d3e',
            textColor: Colors.white,
            fontSize: 16.0,
            webShowClose: true,
          );
        },
      );
    });

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 600) {
              return _buildLargeScreen(size);
            } else {
              return _buildSmallScreen(size);
            }
          },
        ),
      ),
    );
  }

  Widget _buildLargeScreen(Size size) {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Lottie.asset('assets/login.json', fit: BoxFit.cover),
        ),
        Expanded(
          flex: 4,
          child: SingleChildScrollView(child: _buildMainBody(size)),
        ),
      ],
    );
  }

  Widget _buildSmallScreen(Size size) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: size.height),
        child: _buildMainBody(size),
      ),
    );
  }

  Widget _buildMainBody(Size size) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: size.width > 600
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        if (size.width <= 600)
          Lottie.asset(
            'assets/wave.json',
            height: size.height * 0.2,
            width: size.width,
            fit: BoxFit.fill,
          ),
        SizedBox(height: size.height * 0.03),
        Padding(
          padding: const EdgeInsets.only(left: 80.0),
          child: Text('Sign Up', style: kLoginTitleStyle(size)),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(left: 80.0),
          child: Text('Create Account', style: kLoginSubtitleStyle(size)),
        ),
        SizedBox(height: size.height * 0.03),
        Padding(
          padding: const EdgeInsets.only(left: 80.0, right: 80),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Username
                TextFormField(
                  controller: nameController,
                  style: kTextFormFieldStyle(),
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.person,
                      color: AppConstants.primaryColor,
                    ),
                    hintText: 'Username',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter username';
                    } else if (value.length < 4) {
                      return 'At least 4 characters required';
                    } else if (value.length > 13) {
                      return 'Maximum 13 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(height: size.height * 0.02),

                // Email
                TextFormField(
                  controller: emailController,
                  style: kTextFormFieldStyle(),
                  textInputAction: TextInputAction.next,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.email_rounded,
                      color: AppConstants.primaryColor,
                    ),
                    hintText: 'Email',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Email required';
                    if (!RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    ).hasMatch(value)) {
                      return 'Enter a valid email';
                    }
                    return null;
                  },
                ),
                SizedBox(height: size.height * 0.02),

                // Password
                TextFormField(
                  controller: passwordController,
                  style: kTextFormFieldStyle(),
                  textInputAction: TextInputAction.done,
                  obscureText: _isObscure,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.lock_open,
                      color: AppConstants.primaryColor,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isObscure ? Icons.visibility : Icons.visibility_off,
                        color: AppConstants.primaryColor,
                      ),
                      onPressed: () {
                        setState(() {
                          _isObscure = !_isObscure;
                        });
                      },
                    ),
                    hintText: 'Password',
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter your password';
                    } else if (value.length < 6) {
                      return 'At least 6 characters required';
                    } else if (value.length > 13) {
                      return 'Maximum 13 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(height: size.height * 0.01),

                Text(
                  'Creating an account means you\'re okay with our Terms of Services and Privacy Policy',
                  style: kLoginTermsAndPrivacyStyle(size),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: size.height * 0.02),

                signUpButton(),
                SizedBox(height: size.height * 0.03),

                // Navigate to Login
                GestureDetector(
                  onTap: () {
                    context.go('/app/auth/login');
                    _formKey.currentState?.reset();
                    nameController.clear();
                    emailController.clear();
                    passwordController.clear();
                  },
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: RichText(
                      text: TextSpan(
                        text: 'Already have an account?',
                        style: kHaveAnAccountStyle(size),
                        children: [
                          TextSpan(
                            text: " Login",
                            style: kLoginOrSignUpTextStyle(size),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget signUpButton() {
    final authState = ref.watch(authControllerProvider);

    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.all(
            const Color.fromARGB(255, 6, 6, 7),
          ),
          shape: WidgetStateProperty.all(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          ),
        ),
        onPressed: authState.isLoading
            ? null
            : () {
                if (_formKey.currentState!.validate()) {
                  ref
                      .read(authControllerProvider.notifier)
                      .register(
                        nameController.text,
                        emailController.text,
                        passwordController.text,
                      );
                }
              },
        child: authState.isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text('Sign Up'),
      ),
    );
  }
}
