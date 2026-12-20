

import 'dart:convert';
import 'dart:developer';
import 'dart:io' show Platform;
import 'dart:math' hide log;
import 'package:active_ecommerce_cms_demo_app/app_config.dart';
import 'package:active_ecommerce_cms_demo_app/custom/toast_component.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/auth_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/other_config.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/auth_repository.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/profile_repository.dart';
import 'package:active_ecommerce_cms_demo_app/screens/auth/password_forget.dart';
import 'package:active_ecommerce_cms_demo_app/screens/auth/registration.dart';
import 'package:active_ecommerce_cms_demo_app/screens/auth/widgets/auth_widgets.dart';
import 'package:active_ecommerce_cms_demo_app/screens/main.dart';
import 'package:active_ecommerce_cms_demo_app/ui_elements/auth_ui.dart';
import 'package:active_facebook_auth/active_facebook_auth.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:flutter_web_auth_2/flutter_web_auth_2.dart';
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';
import '../../custom/loading.dart';
import '../../data_model/login_response.dart';
import '../../repositories/address_repository.dart';
import 'otp.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  String _loginBy = "email";
  String initialCountry = 'US';
  var countriesCode = <String?>[];
  String? _phone = "";

  // reCAPTCHA v3 setup
  late final WebViewController _controller;
  final String _recaptchaUrl = "${AppConfig.BASE_URL}/google-recaptcha";
  String googleRecaptchaKey = "";

  //controllers
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.bottom],
    );
    fetchCountry();
    if (recaptcha_customer_login.$) {
      _setupWebViewController();
    }
  }

  void _setupWebViewController() {
    late final PlatformWebViewControllerCreationParams params;

    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final WebViewController controller =
    WebViewController.fromPlatformCreationParams(params);

    controller
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..addJavaScriptChannel(
        'Captcha',
        onMessageReceived: (JavaScriptMessage message) {
          if (!mounted) return;
          if (message.message.isNotEmpty && message.message != "error") {
            log("reCAPTCHA token received");
            setState(() {
              googleRecaptchaKey = message.message;
            });
          }
        },
      )
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (url) {
            log('WebView loaded: $url');
          },
          onWebResourceError: (error) {
            ToastComponent.showDialog("Verification failed,please try again");
          },
          onNavigationRequest: (request) {
            if (request.url.contains("google.com") ||
                request.url.contains("gstatic.com") ||
                request.url.startsWith(_recaptchaUrl)) {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(_recaptchaUrl));

    if (controller.platform is AndroidWebViewController) {
      AndroidWebViewController.enableDebugging(true);
      (controller.platform as AndroidWebViewController)
          .setMediaPlaybackRequiresUserGesture(false);
    }

    _controller = controller;
  }

  fetchCountry() async {
    var data = await AddressRepository().getCountryList();
    data.countries.forEach((c) => countriesCode.add(c.code));
  }

  @override
  void dispose() {
    _phoneNumberController.dispose();
    _emailController.dispose();
    _passwordController.dispose();

    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [
        SystemUiOverlay.top,
        SystemUiOverlay.bottom,
      ],
    );

    super.dispose();
  }

  onPressedLogin(ctx) async {
    FocusScope.of(context).unfocus();
    Loading.show(context);
    var email = _emailController.text.toString();
    var password = _passwordController.text.toString();

    if (_loginBy == 'email' && email.isEmpty) {
      ToastComponent.showDialog(AppLocalizations.of(context)!.enter_email);
      Loading.close();
      return;
    } else if (_loginBy == 'phone' && _phone!.isEmpty) {
      ToastComponent.showDialog(
        AppLocalizations.of(context)!.enter_phone_number,
      );
      Loading.close();
      return;
    } else if (password.isEmpty) {
      ToastComponent.showDialog(AppLocalizations.of(context)!.enter_password);
      Loading.close();
      return;
    }

    var loginResponse = await AuthRepository().getLoginResponse(
      _loginBy == 'email' ? email : _phone,
      password,
      _loginBy,
      googleRecaptchaKey,
    );
    Loading.close();

    temp_user_id.$ = "";
    temp_user_id.save();

    if (loginResponse.result == false) {
      if (loginResponse.message is List) {
        ToastComponent.showDialog(loginResponse.message!.join("\n"));
      } else {
        ToastComponent.showDialog(loginResponse.message!.toString());
      }
    } else {
      ToastComponent.showDialog(loginResponse.message!);
      AuthHelper().setUserData(loginResponse);

      if (OtherConfig.USE_PUSH_NOTIFICATION) {
        final FirebaseMessaging fcm = FirebaseMessaging.instance;
        await fcm.requestPermission(
          alert: true,
          announcement: false,
          badge: true,
          carPlay: false,
          criticalAlert: false,
          provisional: false,
          sound: true,
        );
        String? fcmToken = await fcm.getToken();
        if (fcmToken != null && is_logged_in.$) {
          await ProfileRepository().getDeviceTokenUpdateResponse(fcmToken);
        }
      }

      if (loginResponse.user!.emailVerified!) {
        if (!mounted) return;
        context.go("/");
      } else {
        if ((mail_verification_status.$ && _loginBy == "email") ||
            (mail_verification_status.$ && _loginBy == "phone")) {
          if (!mounted) return;
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => Otp()),
          );
        } else {
          if (!mounted) return;
          context.go("/");
        }
      }
    }
  }

  onPressedFacebookLogin() async {
    try {
      final facebookLogin = await FacebookAuth.instance.login(
        loginBehavior: LoginBehavior.webOnly,
      );

      if (facebookLogin.status == LoginStatus.success) {
        final userData = await FacebookAuth.instance.getUserData();
        var loginResponse = await AuthRepository().getSocialLoginResponse(
          "facebook",
          userData['name'].toString(),
          userData['email'].toString(),
          userData['id'].toString(),
          accessToken: facebookLogin.accessToken!.tokenString,
        );
        if (!mounted) return;
        if (loginResponse.result == false) {
          ToastComponent.showDialog(loginResponse.message!);
        } else {
          ToastComponent.showDialog(loginResponse.message!);
          AuthHelper().setUserData(loginResponse);
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => Main()),
                (route) => false,
          );
          FacebookAuth.instance.logOut();
        }
      } else {
        log("Facebook auth Failed.");
      }
    } on Exception catch (e) {
      log("Facebook login error: $e");
    }
  }

  onPressedGoogleLogin() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

      if (googleUser == null) {
        log("Google sign in was cancelled.");
        return;
      }

      GoogleSignInAuthentication googleSignInAuthentication =
      await googleUser.authentication;
      String? accessToken = googleSignInAuthentication.accessToken;

      var loginResponse = await AuthRepository().getSocialLoginResponse(
        "google",
        googleUser.displayName,
        googleUser.email,
        googleUser.id,
        accessToken: accessToken,
      );
      if (!mounted) return;
      if (loginResponse.result == false) {
        ToastComponent.showDialog(loginResponse.message!);
      } else {
        ToastComponent.showDialog(loginResponse.message!);
        AuthHelper().setUserData(loginResponse);
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => Main()),
              (route) => false,
        );
      }
    } on Exception catch (e) {
      log("Google login error: $e");
    } finally {
      if (await GoogleSignIn().isSignedIn()) {
        GoogleSignIn().disconnect();
      }
    }
  }


  onPressedTwitterLogin() async {
    try {

      final result = await FlutterWebAuth2.authenticate(
        url: "${AppConfig.RAW_BASE_URL}/social-login/redirect/twitter?query=mobile_app",
        callbackUrlScheme: "activeecommerceflutterapp",
        options: const FlutterWebAuth2Options(
          preferEphemeral: true,
        ),
      );
      final Uri uri = Uri.parse(result);
      final String? base64Data = uri.queryParameters['data'];

      if (base64Data != null) {

        String decodedJson = utf8.decode(base64Decode(base64Data));


        LoginResponse loginResponse = loginResponseFromJson(decodedJson);

        if (!mounted) return;

        if (loginResponse.result == false) {
          ToastComponent.showDialog(loginResponse.message!);
        } else {
          ToastComponent.showDialog(loginResponse.message!);


          AuthHelper().setUserData(loginResponse);


          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (context) => Main()),
                (route) => false,
          );
        }
      }
    } catch (e) {
      log("Twitter login error: $e");
      ToastComponent.showDialog("Twitter login failed or cancelled");
    }
  }

  String generateNonce([int length = 32]) {
    final charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
          (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  String sha256ofString(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  signInWithApple() async {
    final rawNonce = generateNonce();
    final nonce = sha256ofString(rawNonce);

    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: nonce,
      );

      var loginResponse = await AuthRepository().getSocialLoginResponse(
        "apple",
        appleCredential.givenName,
        appleCredential.email,
        appleCredential.userIdentifier,
        accessToken: appleCredential.identityToken,
      );
      if (!mounted) return;
      if (loginResponse.result == false) {
        ToastComponent.showDialog(loginResponse.message!);
      } else {
        ToastComponent.showDialog(loginResponse.message!);
        AuthHelper().setUserData(loginResponse);
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => Main()),
              (route) => false,
        );
      }
    } on Exception catch (e) {
      log("Apple sign in error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AuthScreen.buildScreen(
          context,
          "${AppLocalizations.of(context)!.login_to} ${AppConfig.app_name}",
          buildBody(context),
        ),
        if (recaptcha_customer_login.$)
          Positioned(
            bottom: 8.h,
            left: 0,
            right: 0,
            child: SizedBox(
              width: 250.w,
              height: 80.h,
              child: WebViewWidget(controller: _controller),
            ),
          ),
      ],
    );
  }

  Widget buildBody(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // ── Email / Phone label ────────────────────────────────────
              // ── Email / Phone label ─────────────────────
              AuthFieldLabel(
                text: _loginBy == "email"
                    ? AppLocalizations.of(context)!.email_ucf
                    : AppLocalizations.of(context)!.login_screen_phone,
              ),

              SizedBox(height: 6.h),

// ── Email field ─────────────────────────────
              if (_loginBy == "email")
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AuthTextField(
                      controller: _emailController,
                      hintText: "johndoe@example.com",
                      keyboardType: TextInputType.emailAddress,
                    ),

                    SizedBox(height: 6.h),

                    if (otp_addon_installed.$)
                      AuthToggleLink(
                        text: AppLocalizations.of(context)!
                            .or_login_with_a_phone,
                        onTap: () => setState(() => _loginBy = "phone"),
                      ),
                  ],
                )

// ── Phone field ─────────────────────────────
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    AuthPhoneField(
                      countriesCode: countriesCode,
                      controller: _phoneNumberController,
                      onInputChanged: (PhoneNumber number) {
                        setState(() => _phone = number.phoneNumber);
                      },
                    ),

                    SizedBox(height: 6.h),

                    AuthToggleLink(
                      text: AppLocalizations.of(context)!
                          .or_login_with_an_email,
                      onTap: () => setState(() => _loginBy = "email"),
                    ),
                  ],
                ),

              // ── Password label ─────────────────────────────────────────
              AuthFieldLabel(
                text: AppLocalizations.of(context)!.password_ucf,
              ),

              SizedBox(height: 6.h),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  AuthPasswordField(
                    controller: _passwordController,
                  ),

                  SizedBox(height: 6.h),

                  AuthToggleLink(
                    text: AppLocalizations.of(context)!
                        .login_screen_forgot_password,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PasswordForget(),
                        ),
                      );
                    },
                  ),
                ],
              ),

              // ── Login button ───────────────────────────────────────────
              Padding(
                padding: EdgeInsets.only(top: 20.h,bottom: 10.h),
                child: AuthPrimaryButton(
                  label: AppLocalizations.of(context)!
                      .login_screen_log_in,
                  onPressed: () => onPressedLogin(context),
                ),
              ),
              // ── Sign up row ────────────────────────────────────────────
              AuthBottomRow(
                questionText: AppLocalizations.of(context)!
                    .login_screen_or_create_new_account,

                actionText: AppLocalizations.of(context)!
                    .login_screen_sign_up,

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => Registration(),
                    ),
                  );
                },
              ),

              // ── Social login ───────────────────────────────────────────
              if (allow_google_login.$ || allow_facebook_login.$ || Platform.isIOS)
                Padding(
                  padding: EdgeInsets.only(top: 20.h),
                  child: Text(
                    AppLocalizations.of(context)!.login_screen_login_with,
                    style: TextStyle(color: MyTheme.font_grey, fontSize: 12.sp),
                  ),
                ),

              Padding(
                padding: EdgeInsets.only(top: 14.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (allow_google_login.$)
                      InkWell(
                        onTap: onPressedGoogleLogin,
                        child: Image.asset(
                          "assets/google_logo.png",
                          width: 28.w,
                          height: 28.w,
                        ),
                      ),
                    if (allow_facebook_login.$) SizedBox(width: 16.w),
                    if (allow_facebook_login.$)
                      InkWell(
                        onTap: onPressedFacebookLogin,
                        child: Image.asset(
                          "assets/facebook_logo.png",
                          width: 28.w,
                          height: 28.w,
                        ),
                      ),
                    if (allow_twitter_login.$) SizedBox(width: 16.w),
                    if (allow_twitter_login.$)
                      InkWell(
                        onTap: onPressedTwitterLogin,
                        child: Image.asset(
                          "assets/twitter_logo.png",
                          width: 28.w,
                          height: 28.w,
                        ),
                      ),
                  ],
                ),
              ),

              SizedBox(height: 80.h),
            ],
          ),
        ),
      ),
    );
  }
}