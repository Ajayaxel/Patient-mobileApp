import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'therapist_connect_screen.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_layout.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/auth_header.dart';
import '../../../../core/widgets/app_loading_indicator.dart';
import '../../../../core/widgets/app_toast.dart';
import '../bloc/auth_bloc/auth_bloc.dart';
import '../bloc/auth_bloc/auth_event.dart';
import '../bloc/auth_bloc/auth_state.dart';
import '../widgets/country_picker_widget.dart';
import '../widgets/phone_input_field.dart';
import '../widgets/send_via_toggle.dart';
import '../widgets/pin_input_widget.dart';
import '../widgets/auth_text_field.dart';

class PhoneInputScreen extends StatefulWidget {
  const PhoneInputScreen({super.key});

  @override
  State<PhoneInputScreen> createState() => _PhoneInputScreenState();
}

class _PhoneInputScreenState extends State<PhoneInputScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  final TextEditingController _regIdController = TextEditingController();
  
  SendVia _sendVia = SendVia.sms;
  String _countryCode = '+91';
  String _countryFlag = '🇮🇳';
  
  bool _isOtpSent = false;
  int _secondsRemaining = 30;
  Timer? _resendTimer;
  bool _isLoadingShowing = false;

  @override
  void dispose() {
    _phoneController.dispose();
    _otpController.dispose();
    _regIdController.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _showLoadingDialog() {
    if (_isLoadingShowing) return;
    _isLoadingShowing = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: AppLoadingIndicator(radius: 20),
      ),
    ).then((_) {
      _isLoadingShowing = false;
    });
  }

  void _hideLoadingDialog() {
    if (!_isLoadingShowing) return;
    Navigator.of(context, rootNavigator: true).pop();
    _isLoadingShowing = false;
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    setState(() {
      _secondsRemaining = 30;
    });
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining == 0) {
        timer.cancel();
      } else {
        setState(() {
          _secondsRemaining--;
        });
      }
    });
  }

  void _onSendCode() {
    final regId = _regIdController.text.trim();
    final phone = _phoneController.text.trim();

    if (regId.isEmpty) {
      AppToast.showError(context, 'Please enter your Reg ID');
      return;
    }
    if (phone.isEmpty) {
      AppToast.showError(context, 'Please enter your phone number');
      return;
    }
    
    context.read<AuthBloc>().add(
      InitiateLoginEvent(
        regId: regId,
        mobile: phone,
        countryCode: _countryCode,
      ),
    );
  }

  void _onVerifyCode() {
    final regId = _regIdController.text.trim();
    final otp = _otpController.text.trim();

    if (otp.length < 6) {
      AppToast.showError(context, 'Please enter a 6-digit code');
      return;
    }
    
    context.read<AuthBloc>().add(
      VerifyOtpEvent(
        regId: regId,
        otp: otp,
      ),
    );
  }

  void _resendCode() {
    _otpController.clear();
    _onSendCode();
  }

  void _editNumber() {
    _resendTimer?.cancel();
    _otpController.clear();
    context.read<AuthBloc>().add(ResetAuthEvent());
    setState(() {
      _isOtpSent = false;
    });
  }

  void _showCountryPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        final countries = [
          {'name': 'India', 'code': '+91', 'flag': '🇮🇳'},
          {'name': 'United States', 'code': '+1', 'flag': '🇺🇸'},
          {'name': 'United Kingdom', 'code': '+44', 'flag': '🇬🇧'},
          {'name': 'Canada', 'code': '+1', 'flag': '🇨🇦'},
          {'name': 'Australia', 'code': '+61', 'flag': '🇦🇺'},
          {'name': 'Singapore', 'code': '+65', 'flag': '🇸🇬'},
        ];
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(top: 8, bottom: 16),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textLight.withAlpha(50),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const Text(
                'Select Country',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: countries.length,
                  itemBuilder: (context, index) {
                    final country = countries[index];
                    return ListTile(
                      leading: Text(
                        country['flag']!,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(
                        country['name']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textDark,
                        ),
                      ),
                      trailing: Text(
                        country['code']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      onTap: () {
                        setState(() {
                          _countryCode = country['code']!;
                          _countryFlag = country['flag']!;
                        });
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const AuthHeader(),
      body: BlocConsumer<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthLoadingState) {
            _showLoadingDialog();
          } else {
            _hideLoadingDialog();
          }

          if (state is OtpSentState) {
            setState(() {
              _isOtpSent = true;
            });
            _startResendTimer();
            AppToast.showSuccess(context, state.message);
          } else if (state is AuthSuccessState) {
            AppToast.showSuccess(context, 'Verification successful!');
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const TherapistConnectScreen(),
              ),
            );
          } else if (state is AuthFailureState) {
            AppToast.showError(context, state.error);
          }
        },
        builder: (context, state) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: AppLayout.getResponsiveScreenPadding(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(height: AppLayout.getResponsiveSpacing(context, 8)),
                  
                  // Step counter
                  const Text(
                    'STEP 1 OF 6',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textLight,
                      letterSpacing: 1.5,
                    ),
                  ),
                  SizedBox(height: AppLayout.getResponsiveSpacing(context, 16)),
                  
                  // Title text
                  const Text(
                    "What's your phone number?",
                    style: TextStyle(
                      fontSize: 34,
                      fontFamily: 'Georgia',
                      fontWeight: FontWeight.w800,
                      color: AppColors.textDark,
                      height: 1.2,
                    ),
                  ),
                  SizedBox(height: AppLayout.getResponsiveSpacing(context, 12)),
                  
                  // Subtitle
                  const Text(
                    "We'll send a code to confirm it's you.",
                    style: TextStyle(
                      fontSize: 16,
                      height: 1.35,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textMuted,
                    ),
                  ),
                  SizedBox(height: AppLayout.getResponsiveSpacing(context, 24)),

                  // Dynamic user-entry credentials: REG ID
                  if (!_isOtpSent) ...[
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'REG ID',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textLight,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        AuthTextField(
                          controller: _regIdController,
                          hintText: 'e.g. 5FCDD2-0010',
                          textCapitalization: TextCapitalization.characters,
                        ),
                      ],
                    ),
                    SizedBox(height: AppLayout.getResponsiveSpacing(context, 20)),
                  ],

                  // Input fields (Country code + Phone number)
                  const Text(
                    'PHONE NUMBER',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textLight,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Country picker button
                      CountryPickerWidget(
                        flag: _countryFlag,
                        code: _countryCode,
                        onTap: _showCountryPicker,
                      ),
                      const SizedBox(width: 12),

                      // Phone input
                      Expanded(
                        child: PhoneInputField(
                          controller: _phoneController,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: AppLayout.getResponsiveSpacing(context, 24)),

                  // "SEND CODE VIA" Container card
                  SendViaToggle(
                    selectedOption: _sendVia,
                    onChanged: (value) {
                      setState(() {
                        _sendVia = value;
                      });
                    },
                  ),

                  // Responsive, animated OTP Pin Input block
                  AnimatedSize(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeInOut,
                    child: _isOtpSent
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              SizedBox(height: AppLayout.getResponsiveSpacing(context, 24)),
                              const Text(
                                'ENTER CODE',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textLight,
                                  letterSpacing: 1.2,
                                ),
                              ),
                              SizedBox(height: AppLayout.getResponsiveSpacing(context, 12)),
                              PinInputWidget(
                                controller: _otpController,
                                onChanged: (value) {
                                  if (value.length == 6) {
                                    _onVerifyCode();
                                  }
                                },
                              ),
                              SizedBox(height: AppLayout.getResponsiveSpacing(context, 16)),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  _secondsRemaining > 0
                                      ? Text(
                                          'Resend in 0:${_secondsRemaining.toString().padLeft(2, '0')}',
                                          style: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        )
                                      : GestureDetector(
                                          onTap: _resendCode,
                                          child: const Text(
                                            'Resend code',
                                            style: TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                  GestureDetector(
                                    onTap: _editNumber,
                                    child: const Text(
                                      'Edit number',
                                      style: TextStyle(
                                        color: AppColors.primary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppLayout.getResponsiveHorizontalPadding(context),
            vertical: AppLayout.getResponsiveSpacing(context, 16.0),
          ),
          child: AppButton(
            text: _isOtpSent ? 'Verify and continue' : 'Send code',
            onPressed: _isOtpSent ? _onVerifyCode : _onSendCode,
          ),
        ),
      ),
    );
  }
}
