import 'package:SeeView/controller/reset_controller.dart';
import 'package:SeeView/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

class PasswordResetConfirmScreen extends ConsumerStatefulWidget {
  final String token;
  const PasswordResetConfirmScreen({super.key, required this.token});

  @override
  ConsumerState<PasswordResetConfirmScreen> createState() =>
      _PasswordResetConfirmScreenState();
}

class _PasswordResetConfirmScreenState
    extends ConsumerState<PasswordResetConfirmScreen> {
  TextEditingController passwordController = TextEditingController();
  TextEditingController passwordConfirmController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isObscure = true;
  bool _isValidating = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _validateToken());
  }

  @override
  void dispose() {
    passwordController.dispose();
    passwordConfirmController.dispose();
    super.dispose();
  }

  Future<void> _validateToken() async {
    if (widget.token.isEmpty) {
      _handleInvalidToken("Missing reset token");
      return;
    }

    try {
      final isValid = await ref
          .read(resetControllerProvider.notifier)
          .validateResetToken(widget.token);

      if (!isValid && mounted) {
        _handleInvalidToken("Invalid or expired reset link");
      }
    } catch (e) {
      if (mounted) _handleInvalidToken("Connection error");
    } finally {
      if (mounted) setState(() => _isValidating = false);
    }
  }

  void _handleInvalidToken(String message) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.TOP_RIGHT,
      timeInSecForIosWeb: 5,
      backgroundColor: Colors.red,
      webBgColor: '#cb2d3e',
      textColor: Colors.white,
      fontSize: 16.0,
      webShowClose: true,
    );
    context.go('/app/auth/password-reset');
  }

  @override
  Widget build(BuildContext context) {
    if (_isValidating) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    var size = MediaQuery.of(context).size;

    ref.listen(resetControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (_) {
          if (next is AsyncData<bool> && next.value == true) {
            if (previous is AsyncLoading) {
              Fluttertoast.showToast(
                msg: "Password Successfully Reset.",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.TOP_RIGHT,
                timeInSecForIosWeb: 5,
                backgroundColor: Colors.green,
                webBgColor: '#56ab2f',
                textColor: Colors.white,
                fontSize: 16.0,
                webShowClose: true,
              );
              context.go('/app/auth/login');
            }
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

  Widget _buildSmallScreen(Size size) {
    return SingleChildScrollView(child: _buildMainBody(size));
  }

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
              child: Text('Set New Password', style: kLoginTitleStyle(size)),
            ),
            SizedBox(height: size.height * 0.03),
            Padding(
              padding: const EdgeInsets.only(left: 80.0, right: 80),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    SizedBox(height: size.height * 0.02),
                    TextFormField(
                      controller: passwordController,
                      textInputAction: TextInputAction.next,
                      obscureText: _isObscure,
                      decoration: InputDecoration(
                        hintText: "New Password",
                        prefixIcon: Icon(Icons.lock, color: AppConstants.primaryColor),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isObscure
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: AppConstants.primaryColor,
                          ),
                          onPressed: () {
                            setState(() {
                              _isObscure = !_isObscure;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Password required";
                        }
                        if (value.length < 6) {
                          return "Minimum 6 characters";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: size.height * 0.02),
                    TextFormField(
                      controller: passwordConfirmController,
                      textInputAction: TextInputAction.done,
                      obscureText: _isObscure,
                      decoration: InputDecoration(
                        hintText: "Confirm Password",
                        prefixIcon: Icon(
                          Icons.lock_outline,
                          color: AppConstants.primaryColor,
                        ),
                         suffixIcon: IconButton(
                          icon: Icon(
                            _isObscure
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: AppConstants.primaryColor,
                          ),
                          onPressed: () {
                            setState(() {
                              _isObscure = !_isObscure;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Confirm your password";
                        }
                        if (value != passwordController.text) {
                          return "Passwords do not match";
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: size.height * 0.02),
                    passwordResetConfirmButton(),
                    SizedBox(height: size.height * 0.03),
                    GestureDetector(
                      onTap: () {
                        context.push('/app/auth/login');
                        passwordController.clear();
                        passwordConfirmController.clear();
                        _formKey.currentState?.reset();
                      },
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Text(
                          "Back to Login",
                          style: kLoginOrSignUpTextStyle(size),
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

  Widget passwordResetConfirmButton() {
    final isLoading = ref.watch(resetControllerProvider).isLoading;

    return SizedBox(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color.fromARGB(255, 6, 6, 7),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        onPressed: isLoading
            ? null
            : () async {
                if (_formKey.currentState!.validate()) {
                  await ref
                      .read(resetControllerProvider.notifier)
                      .confirmPasswordReset(
                        token: widget.token,
                        newPassword: passwordController.text.trim(),
                      );
                }
              },
        child: isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                "Reset Password",
                style: TextStyle(color: Colors.white),
              ),
      ),
    );
  }
}
