
import 'dart:developer';
import 'package:active_ecommerce_cms_demo_app/app_config.dart';
import 'package:active_ecommerce_cms_demo_app/custom/aiz_route.dart';
import 'package:active_ecommerce_cms_demo_app/custom/toast_component.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/other_config.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/auth_repository.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/profile_repository.dart';
import 'package:active_ecommerce_cms_demo_app/screens/auth/widgets/auth_widgets.dart';
import 'package:active_ecommerce_cms_demo_app/screens/home.dart';
import 'package:active_ecommerce_cms_demo_app/screens/privacy_policy_screen.dart';
import 'package:active_ecommerce_cms_demo_app/ui_elements/auth_ui.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl_phone_number_input/intl_phone_number_input.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:validators/validators.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../custom/loading.dart';
import '../../helpers/auth_helper.dart';
import '../../repositories/address_repository.dart';
import '../main.dart';
import 'otp.dart';

class Registration extends StatefulWidget {
  const Registration({super.key});

  @override
  State<Registration> createState() => _RegistrationState();
}

class _RegistrationState extends State<Registration> {
  String _registerBy = "email";
  String initialCountry = 'US';
  var countriesCode = <String?>[];

  // reCAPTCHA v3 setup
  late WebViewController _controller;
  bool _isWebViewReady = false;
  final String _recaptchaUrl = "${AppConfig.BASE_URL}/google-recaptcha";
  String googleRecaptchaKey = "";

  String? _phone = "";
  bool? _isAgree = false;

  // controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _passwordConfirmController =
  TextEditingController();

  @override
  void initState() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.bottom],
    );
    super.initState();
    fetchCountry();
    if (recaptcha_customer_register.$) {
      _setupWebViewController();
    }
  }

  void _setupWebViewController() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            if (mounted) setState(() => _isWebViewReady = false);
          },
          onPageFinished: (String url) async {
            await _controller.runJavaScript('''
              function onRecaptchaSuccess(token) { Captcha.postMessage(token); }
              window.addEventListener('message', function(event) {
                if (event.data.type === 'GET_RECAPTCHA_TOKEN') {
                  if (typeof grecaptcha !== 'undefined' && typeof grecaptcha.execute !== 'undefined') {
                    grecaptcha.execute();
                  }
                }
              });
            ''');
            if (mounted) setState(() => _isWebViewReady = true);
          },
          onWebResourceError: (WebResourceError error) {
            if (mounted) setState(() => _isWebViewReady = false);
          },
          onNavigationRequest: (NavigationRequest request) {
            if (request.url == _recaptchaUrl ||
                request.url.contains('google.com/recaptcha')) {
              return NavigationDecision.navigate;
            } else if (request.url.startsWith('http')) {
              _launchUrl(request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..addJavaScriptChannel(
        'Captcha',
        onMessageReceived: (JavaScriptMessage message) {
          if (mounted &&
              message.message.isNotEmpty &&
              message.message != "error") {
            setState(() => googleRecaptchaKey = message.message);
          } else {
            _getRecaptchaToken();
          }
        },
      );
    _loadWebView();
  }

  void _loadWebView() async {
    try {
      await _controller.loadRequest(Uri.parse(_recaptchaUrl));
    } catch (e) {
      log('Error loading WebView: $e');
    }
  }

  void _getRecaptchaToken() async {
    if (!_isWebViewReady) return;
    try {
      await _controller.runJavaScript('''
        if (typeof grecaptcha !== 'undefined' && typeof grecaptcha.execute !== 'undefined') {
          grecaptcha.execute();
        } else { Captcha.postMessage('error'); }
      ''');
    } catch (e) {
      log('Error executing reCAPTCHA: $e');
    }
  }

  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      log('Could not launch $url');
    }
  }

  fetchCountry() async {
    var data = await AddressRepository().getCountryList();
    data.countries.forEach((c) => countriesCode.add(c.code));
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.manual,
      overlays: [SystemUiOverlay.top, SystemUiOverlay.bottom],
    );
    super.dispose();
  }

  onPressSignUp() async {
    if (recaptcha_customer_register.$ &&
        (!_isWebViewReady || googleRecaptchaKey.isEmpty)) {
      ToastComponent.showDialog("Please wait for reCAPTCHA to load");
      _getRecaptchaToken();
      return;
    }

    Loading.show(context);

    var name = _nameController.text.toString();
    var email = _emailController.text.toString();
    var password = _passwordController.text.toString();
    var passwordConfirm = _passwordConfirmController.text.toString();

    if (name == "") {
      Loading.close();
      ToastComponent.showDialog(AppLocalizations.of(context)!.enter_your_name);
      return;
    } else if (_registerBy == 'email' && (email == "" || !isEmail(email))) {
      Loading.close();
      ToastComponent.showDialog(AppLocalizations.of(context)!.enter_email);
      return;
    } else if (_registerBy == 'phone' && _phone == "") {
      Loading.close();
      ToastComponent.showDialog(
        AppLocalizations.of(context)!.enter_phone_number,
      );
      return;
    } else if (password == "") {
      Loading.close();
      ToastComponent.showDialog(AppLocalizations.of(context)!.enter_password);
      return;
    } else if (passwordConfirm == "") {
      Loading.close();
      ToastComponent.showDialog(
        AppLocalizations.of(context)!.confirm_your_password,
      );
      return;
    } else if (password.length < 6) {
      Loading.close();
      ToastComponent.showDialog(
        AppLocalizations.of(
          context,
        )!.password_must_contain_at_least_6_characters,
      );
      return;
    } else if (password != passwordConfirm) {
      Loading.close();
      ToastComponent.showDialog(
        AppLocalizations.of(context)!.passwords_do_not_match,
      );
      return;
    }

    var signupResponse = await AuthRepository().getSignupResponse(
      name,
      _registerBy == 'email' ? email : _phone,
      password,
      passwordConfirm,
      _registerBy,
      googleRecaptchaKey,
    );
    Loading.close();

    if (signupResponse.result == false) {
      var message = "";
      signupResponse.message.forEach((value) {
        message += value + "\n";
      });
      ToastComponent.showDialog(message);
      if (recaptcha_customer_register.$) {
        setState(() => googleRecaptchaKey = "");
        _getRecaptchaToken();
      }
    } else {
      ToastComponent.showDialog(signupResponse.message);
      AuthHelper().setUserData(signupResponse);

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
        if (is_logged_in.$ == true) {
          await ProfileRepository().getDeviceTokenUpdateResponse(fcmToken!);
        }
      }

      if (!mounted) return;
      if ((mail_verification_status.$ && _registerBy == "email") ||
          _registerBy == "phone") {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => Otp()),
        );
      } else {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => Main()),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AuthScreen.buildScreen(
          context,
          "${AppLocalizations.of(context)!.join_ucf} ${AppConfig.app_name}",
          buildBody(context),
        ),
        if (recaptcha_customer_register.$)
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
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Name ──────────────────────────────────────────────────────
          AuthFieldLabel(text: AppLocalizations.of(context)!.name_ucf),
          AuthTextField(
            controller: _nameController,
            hintText: "John Doe",
            keyboardType: TextInputType.name,
          ),
          SizedBox(height: 10.h),

          // ── Email / Phone label ────────────────────────────────────────
          AuthFieldLabel(
            text: _registerBy == "email"
                ? AppLocalizations.of(context)!.email_ucf
                : AppLocalizations.of(context)!.phone_ucf,
          ),

          // ── Email field ────────────────────────────────────────────────
          if (_registerBy == "email") ...[
            AuthTextField(
              controller: _emailController,
              hintText: "johndoe@example.com",
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 5.h),
            if (otp_addon_installed.$)
              Align(
                alignment: Alignment.centerRight,
                child: AuthToggleLink(
                  text: AppLocalizations.of(context)!.or_register_with_a_phone,
                  onTap: () => setState(() => _registerBy = "phone"),
                ),
              ),
          ] else ...[
            // ── Phone field ──────────────────────────────────────────────
            AuthPhoneField(
              countriesCode: countriesCode,
              controller: _phoneNumberController,
              onInputChanged: (PhoneNumber number) {
                setState(() => _phone = number.phoneNumber);
              },
            ),
            SizedBox(height: 5.h),
            Align(
              alignment: Alignment.centerRight,
              child: AuthToggleLink(
                text: AppLocalizations.of(context)!.or_register_with_an_email,
                onTap: () => setState(() => _registerBy = "email"),
              ),
            ),
          ],
          SizedBox(height: 2.h),

          // ── Password ───────────────────────────────────────────────────
          AuthFieldLabel(text: AppLocalizations.of(context)!.password_ucf),
          AuthPasswordField(controller: _passwordController),
          SizedBox(height: 4.h),
          Text(
            AppLocalizations.of(
              context,
            )!.password_must_contain_at_least_6_characters,
            style: TextStyle(
              color: MyTheme.textfield_grey,
              fontStyle: FontStyle.italic,
              fontSize: 11.sp,
            ),
          ),
          SizedBox(height: 8.h),

          // ── Confirm Password ───────────────────────────────────────────
          AuthFieldLabel(
            text: AppLocalizations.of(context)!.retype_password_ucf,
          ),
          AuthPasswordField(controller: _passwordConfirmController),
          SizedBox(height: 16.h),

          // ── Terms & Privacy checkbox ───────────────────────────────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                height: 18.w,
                width: 18.w,
                child: Checkbox(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                  value: _isAgree,
                  activeColor: MyTheme.accent_color,
                  onChanged: (newValue) => setState(() => _isAgree = newValue),
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                child: RichText(
                  maxLines: 2,
                  text: TextSpan(
                    style: TextStyle(
                      color: MyTheme.font_grey,
                      fontSize: 12.sp,
                    ),
                    children: [
                      const TextSpan(text: "I agree to the"),
                      TextSpan(
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            AIZRoute.push(
                              context,
                              CommonPolicyPage(
                                title: "Terms And Conditions",
                                slug: "terms",
                              ),
                            );
                          },
                        style: TextStyle(
                          color: MyTheme.accent_color,
                          fontSize: 12.sp,
                        ),
                        text: " Terms Conditions",
                      ),
                      const TextSpan(text: " &"),
                      TextSpan(
                        recognizer: TapGestureRecognizer()
                          ..onTap = () {
                            AIZRoute.push(
                              context,
                              CommonPolicyPage(
                                title: "Privacy Policy",
                                slug: "privacy-policy",
                              ),
                            );
                          },
                        text: " Privacy Policy",
                        style: TextStyle(
                          color: MyTheme.accent_color,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 15.h),

          // ── Sign Up button ─────────────────────────────────────────────
          AuthPrimaryButton(
            label: AppLocalizations.of(context)!.sign_up_ucf,
            onPressed: (_isAgree ?? false) ? onPressSignUp : null,
          ),
          SizedBox(height: 10.h),

          // ── Already have account row ───────────────────────────────────
          AuthBottomRow(
            questionText:
            AppLocalizations.of(context)!.already_have_an_account,
            actionText: AppLocalizations.of(context)!.log_in,
            onTap: () => context.push('/users/login'),
          ),

          SizedBox(height: 80.h),
        ],
      ),
    );
  }
}