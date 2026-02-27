import 'package:SeeView/controller/reset_controller.dart';
import 'package:SeeView/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

class PasswordResetScreen extends ConsumerStatefulWidget {
  const PasswordResetScreen({super.key});

  @override
  ConsumerState<PasswordResetScreen> createState() =>
      _PasswordResetScreenState();
}

class _PasswordResetScreenState extends ConsumerState<PasswordResetScreen> {
  TextEditingController emailController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.invalidate(resetControllerProvider));
  }

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;

    ref.listen(resetControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (success) {
          if (success == true) {
            Fluttertoast.showToast(
              msg: "If that email exists, a reset link has been sent.",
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
          child: Text('Request Password Reset', style: kLoginTitleStyle(size)),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(left: 80.0),
          child: Text(
            'We\'re all forgetful at times',
            style: kLoginSubtitleStyle(size),
          ),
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
                  controller: emailController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    prefixIcon: Icon(
                      Icons.email_rounded,
                      color: AppConstants.primaryColor,
                    ),
                    hintText: 'gmail',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(15)),
                    ),
                  ),
                  // The validator receives the text that the user has entered.
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter gmail';
                    }
                    final emailRegex = RegExp(
                      r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                    );
                    if (!emailRegex.hasMatch(value)) {
                      return 'Please enter a valid email address';
                    }
                    return null;
                  },
                ),
                SizedBox(height: size.height * 0.04),

                /// Password Reset Button
                passwordResetButton(),
                SizedBox(height: size.height * 0.03),

                /// Navigate To Login Screen
                GestureDetector(
                  onTap: () {
                    context.push('/app/auth/login');
                    emailController.clear();
                    _formKey.currentState?.reset();
                  },
                  child: MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: RichText(
                      text: TextSpan(
                        text: 'Suddenly remember your password?',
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

  // Password Reset Button
  Widget passwordResetButton() {
    final authState = ref.watch(resetControllerProvider);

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
                  await ref
                      .read(resetControllerProvider.notifier)
                      .requestPasswordReset(emailController.text.trim());
                }
              },

        child: authState.isLoading
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : const Text(
                'Request Password Reset',
                style: TextStyle(color: Colors.white),
              ),
      ),
    );
  }
}
