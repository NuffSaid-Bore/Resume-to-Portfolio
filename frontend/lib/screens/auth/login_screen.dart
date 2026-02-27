import 'package:SeeView/controller/auth_controller.dart';
import 'package:SeeView/providers/upload_provider.dart';
import 'package:flutter/material.dart';
import 'package:SeeView/core/constants.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  TextEditingController nameController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool _isObscure = true;

  @override
  void initState() {
    super.initState();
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
    var size = MediaQuery.of(context).size;

    ref.listen(authControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (isLoggedIn) {
          if (!isLoggedIn) return;
          Fluttertoast.showToast(
            msg: "You have been Logged in Successfully!",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.TOP_RIGHT,
            timeInSecForIosWeb: 5,
            backgroundColor: Colors.green,
            webBgColor: '#56ab2f',
            textColor: Colors.white,
            fontSize: 16.0,
            webShowClose: true,
          );

          final pending = ref.read(pendingUploadProvider);

          final role = ref.read(userRoleProvider);

          if (pending != null) {
            ref.read(pendingUploadProvider.notifier).state = null;
            final target = (role == 'ADMIN')
                ? '/app/admin/dashboard'
                : '/app/welcome';
            context.go(target, extra: pending);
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

  /// For large screens
  Widget _buildLargeScreen(Size size) {
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Lottie.asset('assets/login.json', fit: BoxFit.cover),
          ),
        ),
        Expanded(
          flex: 4,
          child: SingleChildScrollView(child: _buildMainBody(size)),
        ),
      ],
    );
  }

  /// For Small screens
  Widget _buildSmallScreen(Size size) {
    return SingleChildScrollView(
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: size.height),
        child: _buildMainBody(size),
      ),
    );
  }

  /// Main Body
  Widget _buildMainBody(Size size) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: size.width > 600
          ? MainAxisAlignment.center
          : MainAxisAlignment.start,
      children: [
        size.width > 600
            ? Container()
            : Lottie.asset(
                'assets/wave.json',
                height: size.height * 0.2,
                width: size.width,
                fit: BoxFit.fill,
              ),
        SizedBox(height: size.height * 0.03),
        Padding(
          padding: const EdgeInsets.only(left: 80.0),
          child: Text('Login', style: kLoginTitleStyle(size)),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(left: 80.0),
          child: Text('Welcome Back Catchy', style: kLoginSubtitleStyle(size)),
        ),
        SizedBox(height: size.height * 0.03),
        Padding(
          padding: const EdgeInsets.only(left: 80.0, right: 80),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                /// username or Gmail
                TextFormField(
                  style: kTextFormFieldStyle(),
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.person,
                      color: AppConstants.primaryColor,
                    ),
                    hintText: 'Username or Gmail',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  controller: nameController,
                  // The validator receives the text that the user has entered.
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter username or email';
                    } else if (value.length < 4) {
                      return 'at least enter 4 characters';
                    } else if (value.length > 30) {
                      return 'maximum character is 30';
                    }
                    return null;
                  },
                ),
                SizedBox(height: size.height * 0.02),

                /// password
                TextFormField(
                  style: kTextFormFieldStyle(),
                  controller: passwordController,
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
                  // The validator receives the text that the user has entered.
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter some text';
                    } else if (value.length < 7) {
                      return 'at least enter 6 characters';
                    } else if (value.length > 20) {
                      return 'maximum character is 20';
                    }
                    return null;
                  },
                  textInputAction: TextInputAction.done,
                ),
                SizedBox(height: size.height * 0.01),
                Text(
                  'Creating an account means you\'re okay with our Terms of Services and our Privacy Policy',
                  style: kLoginTermsAndPrivacyStyle(size),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: size.height * 0.02),

                /// Login Button
                loginButton(),
                SizedBox(height: size.height * 0.03),

                GestureDetector(
                  onTap: () {
                    context.push('/app/auth/password-reset');
                    nameController.clear();
                    emailController.clear();
                    passwordController.clear();
                    _formKey.currentState?.reset();
                  },
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: RichText(
                      text: TextSpan(
                        text: 'Forgot your password?',
                        style: kHaveAnAccountStyle(size),
                        children: [
                          TextSpan(
                            text: " Reset Password",
                            style: kLoginOrSignUpTextStyle(size),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                SizedBox(height: size.height * 0.02),

                /// Navigate To Login Screen
                GestureDetector(
                  onTap: () {
                    context.push('/app/auth/signup');
                    nameController.clear();
                    emailController.clear();
                    passwordController.clear();
                    _formKey.currentState?.reset();
                  },
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: RichText(
                      text: TextSpan(
                        text: 'Don\'t have an account?',
                        style: kHaveAnAccountStyle(size),
                        children: [
                          TextSpan(
                            text: " Sign up",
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

  // Login Button
  Widget loginButton() {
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
            : () async {
                if (_formKey.currentState!.validate()) {
                  ref
                      .read(authControllerProvider.notifier)
                      .login(nameController.text, passwordController.text);
                }
              },
        child: authState.isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : const Text('Login'),
      ),
    );
  }
}
