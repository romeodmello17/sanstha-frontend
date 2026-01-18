import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sanstha_app/screens/mobile_login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/auth_service.dart';
import '../services/registration_service.dart';
import '../utils/app_localization.dart';
import '../utils/language_provider.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  static const saffron = Color(0xFFFF9800);
  static const creamBg = Color(0xFFFFF8ED);
  static const softYellow = Color(0xFFFFE9B5);
  static const maroon = Color(0xFF8B1E1E);

  int currentStep = 0;
  final PageController _pageController = PageController();

  final _formKeys = [
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
    GlobalKey<FormState>(),
  ];

  File? selectedPhoto;
  final ImagePicker _picker = ImagePicker();

  // Controllers
  final TextEditingController fullName = TextEditingController();
  final TextEditingController fullAddress = TextEditingController();
  final TextEditingController villageAddress = TextEditingController();
  final TextEditingController city = TextEditingController();
  final TextEditingController aadhar = TextEditingController();
  final TextEditingController age = TextEditingController();
  final TextEditingController mobile = TextEditingController();
  final TextEditingController otp = TextEditingController();
  final TextEditingController initiationPlace = TextEditingController();

  bool spiritualInitiation = false;
  bool isMalkari = false;
  DateTime? initiationDate;
  List<String> selectedWaris = [];
  String devoteeType = "MAIN";

  bool otpSent = false;
  bool otpVerified = false;
  bool sendingOtp = false;
  bool verifyingOtp = false;

  final List<String> wariOptions = [
    "आळंदी वारी",
    "त्र्यंबकेश्वर वारी",
    "पंढरपूर वारी",
    "आषाढी वारी",
    "कार्तिकी वारी",
    "माघ वारी",
  ];

  @override
  void dispose() {
    _pageController.dispose();
    fullName.dispose();
    fullAddress.dispose();
    villageAddress.dispose();
    city.dispose();
    aadhar.dispose();
    age.dispose();
    mobile.dispose();
    otp.dispose();
    initiationPlace.dispose();
    super.dispose();
  }

  void nextStep() {
    if (_formKeys[currentStep].currentState?.validate() ?? false) {
      if (currentStep == 0 && !otpVerified) {
        showMsg("कृपया प्रथम मोबाईल नंबरची पडताळणी करा");
        return;
      }

      if (currentStep < 3) {
        setState(() => currentStep++);
        _pageController.animateToPage(
          currentStep,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      }
    }
  }

  void previousStep() {
    if (currentStep > 0) {
      setState(() => currentStep--);
      _pageController.animateToPage(
        currentStep,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  // OTP Functions
  void sendOtp() async {
    final mobileNumber = mobile.text.trim();

    if (!RegExp(r'^[6-9][0-9]{9}$').hasMatch(mobileNumber)) {
      showMsg("कृपया वैध १० अंकी मोबाईल नंबर टाका");
      return;
    }

    setState(() => sendingOtp = true);

    final exists = await AuthService.checkMobileExists(mobileNumber);

    if (exists) {
      setState(() => sendingOtp = false);
      showMsg("हा नंबर आधीच नोंदणीकृत आहे");
      return;
    }

    // 🚀 TEST MODE: Skip OTP
    if (TEST_MODE) {
      setState(() {
        sendingOtp = false;
        otpSent = true;
        otpVerified = true; // Auto-verify
      });

      showMsg("TEST MODE: OTP Skipped ✅");
      return;
    }

    // 🔐 REAL OTP FLOW
    final success = await AuthService.sendOtp(mobileNumber);

    setState(() {
      sendingOtp = false;
      otpSent = success;
    });

    success ? showMsg("OTP Sent") : showMsg("OTP Failed");
  }


  void verifyOtp() async {
    setState(() => verifyingOtp = true);

    final token = await AuthService.verifyOtp(mobile.text, otp.text);

    setState(() => verifyingOtp = false);

    if (token != null) {
      setState(() => otpVerified = true);
      showMsg("मोबाईल पडताळणी झाली ✅");
    } else {
      showMsg("Invalid OTP ❌");
    }
  }

  // Photo Functions
  Future<void> pickFromCamera() async {
    final image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() => selectedPhoto = File(image.path));
    }
  }

  Future<void> pickFromGallery() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => selectedPhoto = File(image.path));
    }
  }

  // Submit Function
  void submit() async {
    if (!(_formKeys[3].currentState?.validate() ?? false)) return;

    if (selectedPhoto == null) {
      showMsg("कृपया आपला फोटो अपलोड करा");
      return;
    }

    final data = {
      "fullName": fullName.text.trim(),
      "fullAddress": fullAddress.text.trim(),
      "villageAddress": villageAddress.text.trim(),
      "city": city.text.trim(),
      "aadharNumber": aadhar.text.trim(),
      "mobile": mobile.text.trim(),
      "age": int.parse(age.text.trim()),
      "spiritualInitiation": spiritualInitiation ? "true" : "false",
      "initiationDate": initiationDate == null
          ? ""
          : initiationDate!.toIso8601String().split("T")[0],
      "initiationPlace": initiationPlace.text.trim(),
      "isMalkariDevotee": isMalkari ? "true" : "false",
      "wariParticipation": selectedWaris.join(","),
      "devoteeType": devoteeType,
    };

    final success = await RegistrationService.registerUser(data);

    if (success) {
      await RegistrationService.uploadPhoto(selectedPhoto!, mobile.text);

      showMsg("नोंदणी पूर्ण झाली 🎉");
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool("isRegistered", true);
      await prefs.setBool("isLoggedIn", false);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const mobile_login_screen()),
      );
    } else {
      showMsg("नोंदणी अयशस्वी झाली ❌");
    }
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: maroon));
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>().locale.languageCode;
    final t = AppLocalization(Locale(lang));

    return Scaffold(
      backgroundColor: creamBg,
      appBar: AppBar(
        backgroundColor: saffron,
        elevation: 0,
        title: Text(
          t.translate("register_form"),
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Progress Bar Section
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "4 पैकी टप्पा ${currentStep + 1}",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: maroon,
                        letterSpacing: 1.2,
                      ),
                    ),
                    Text(
                      "${((currentStep + 1) * 25)}% पूर्ण झाले",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: maroon,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: (currentStep + 1) / 4,
                    backgroundColor: softYellow.withValues(alpha: 0.3),
                    valueColor: AlwaysStoppedAnimation<Color>(maroon),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStepIndicator(0, t.translate("personal"), Icons.person),
                    _buildStepIndicator(1, t.translate("address"), Icons.location_on),
                    _buildStepIndicator(2, t.translate("spiritual"), Icons.self_improvement),
                    _buildStepIndicator(3, "photo", Icons.camera_alt),
                  ],
                ),
              ],
            ),
          ),

          // Page Content
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _buildPersonalDetailsStep(t),
                _buildAddressStep(t),
                _buildSpiritualStep(t),
                _buildPhotoStep(t),
              ],
            ),
          ),

          // Navigation Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                if (currentStep > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: previousStep,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        side: BorderSide(color: saffron, width: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        "मागे जा",
                        style: TextStyle(
                          color: saffron,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                if (currentStep > 0) const SizedBox(width: 12),
                Expanded(
                  flex: currentStep == 0 ? 1 : 1,
                  child: ElevatedButton(
                    onPressed: currentStep == 3 ? submit : nextStep,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: currentStep == 3 ? maroon : saffron,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          currentStep == 3
                              ? "नोंदणी पूर्ण करा"
                              : "पुढे जा",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          currentStep == 3 ? Icons.check : Icons.arrow_forward,
                          color: Colors.white,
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

  Widget _buildStepIndicator(int step, String label, IconData icon) {
    final isActive = currentStep == step;
    final isCompleted = currentStep > step;

    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: isCompleted
                ? maroon
                : isActive
                ? saffron
                : softYellow.withOpacity(0.3),
            shape: BoxShape.circle,
            border: Border.all(
              color: isActive ? saffron : Colors.transparent,
              width: 3,
            ),
          ),
          child: Icon(
            isCompleted ? Icons.check : icon,
            color: isCompleted || isActive ? Colors.white : Colors.grey,
            size: 24,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
            color: isActive ? saffron : Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalDetailsStep(AppLocalization t) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKeys[0],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildSectionHeader
                  (t.translate(
                    "personal details"),null
                ),
              ],
            ),
            const SizedBox(height: 22),

            _buildTextField(
              label: t.translate("fullName"),
              controller: fullName,
              icon: Icons.person_outline,
            ),

            _buildTextField(
              label: t.translate("age"),
              controller: age,
              icon: Icons.cake_outlined,
              keyboardType: TextInputType.number,
            ),

            _buildTextField(
              label: t.translate("aadhar"),
              controller: aadhar,
              icon: Icons.credit_card,
              keyboardType: TextInputType.number,
              maxLength: 12,
            ),

            _buildTextField(
              label: t.translate("mobile"),
              controller: mobile,
              icon: Icons.phone_android,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              enabled: !otpVerified,
            ),

            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: otpVerified ? null : (sendingOtp ? null : sendOtp),
                style: ElevatedButton.styleFrom(
                  backgroundColor: otpVerified ? Colors.green : saffron,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: sendingOtp
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Icon(otpVerified ? Icons.check_circle : Icons.send),
                label: Text(
                  otpVerified ? "ओटीपी तपासणी यशस्वी झाली ✅" : t.translate("send_otp"),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),

            if (otpSent && !otpVerified) ...[
              const SizedBox(height: 16),
              _buildTextField(
                label: t.translate("Enter OTP"),
                controller: otp,
                icon: Icons.lock_outline,
                keyboardType: TextInputType.number,
                maxLength: 6,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: verifyingOtp ? null : verifyOtp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: saffron,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: verifyingOtp
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.verified_user),
                  label: Text(
                    t.translate("verify_otp"),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAddressStep(AppLocalization t) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKeys[1],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(t.translate("address details"), null
            ),
            const SizedBox(height: 22),

            _buildTextField(
              label: t.translate("full_address"),
              controller: fullAddress,
              icon: Icons.home_outlined,
              maxLines: 3,
            ),

            _buildTextField(
              label: t.translate("village_address"),
              controller: villageAddress,
              icon: Icons.location_city_outlined,
            ),

            _buildTextField(
              label: t.translate("city"),
              controller: city,
              icon: Icons.apartment_outlined,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpiritualStep(AppLocalization t) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKeys[2],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(t.translate(
              "spiritual details"),null
            ),
            const SizedBox(height: 22),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: softYellow, width: 2),
              ),
              child: SwitchListTile(
                title: Text(
                  t.translate("spiritual_initiation"),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                value: spiritualInitiation,
                activeColor: maroon,
                onChanged: (v) => setState(() => spiritualInitiation = v),
              ),
            ),

            if (spiritualInitiation) ...[
              const SizedBox(height: 16),

              InkWell(
                onTap: () async {
                  final date = await showDatePicker(
                    context: context,
                    firstDate: DateTime(1950),
                    lastDate: DateTime.now(),
                    initialDate: initiationDate ?? DateTime.now(),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: ColorScheme.light(
                            primary: saffron,
                            onPrimary: Colors.white,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );
                  if (date != null) setState(() => initiationDate = date);
                },
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.calendar_today, color: saffron),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(t.translate("initiation_date"),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              initiationDate == null
                                  ? "2020-02-20"
                                  : initiationDate.toString().split(" ")[0],
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              _buildTextField(
                label: t.translate("initiation_place"),
                controller: initiationPlace,
                icon: Icons.place_outlined,
              ),
            ],

            const SizedBox(height: 16),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: softYellow, width: 2),
              ),
              child: SwitchListTile(
                title: Text(
                  t.translate("malkari"),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                value: isMalkari,
                activeColor: maroon,
                onChanged: (v) => setState(() => isMalkari = v),
              ),
            ),

            const SizedBox(height: 24),

            Text(
              t.translate("wari"),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: maroon,
              ),
            ),
            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: wariOptions.map((wari) {
                final selected = selectedWaris.contains(wari);
                return FilterChip(
                  label: Text(wari),
                  selected: selected,
                  selectedColor: saffron,
                  backgroundColor: Colors.white,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  ),
                  side: BorderSide(
                    color: selected ? saffron : Colors.grey.shade300,
                    width: 2,
                  ),
                  onSelected: (v) {
                    setState(() {
                      selected
                          ? selectedWaris.remove(wari)
                          : selectedWaris.add(wari);
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            _buildSectionHeader("साधक", null),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: softYellow, width: 2),
              ),
              child: Column(
                children: [
                  RadioListTile(
                    title: Text(t.translate("main_devotee")),
                    value: "MAIN",
                    groupValue: devoteeType,
                    activeColor: maroon,
                    onChanged: (v) => setState(() => devoteeType = v!),
                  ),
                  Divider(height: 1, color: Colors.grey.shade200),
                  RadioListTile(
                    title: Text(t.translate("secondary_devotee")),
                    value: "SECONDARY",
                    groupValue: devoteeType,
                    activeColor: maroon,
                    onChanged: (v) => setState(() => devoteeType = v!),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhotoStep(AppLocalization t) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Form(
        key: _formKeys[3],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              "प्रोफाइल फोटो",null
            ),
            const SizedBox(height: 22),

            Center(
              child: Stack(
                children: [
                  Container(
                    width: 180,
                    height: 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      border: Border.all(color: saffron, width: 4),
                      boxShadow: [
                        BoxShadow(
                          color: saffron.withOpacity(0.2),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: selectedPhoto != null
                        ? ClipOval(
                            child: Image.file(
                              selectedPhoto!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Icon(
                            Icons.person,
                            size: 80,
                            color: Colors.grey.shade300,
                          ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: saffron,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 3),
                      ),
                      child: const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: softYellow.withOpacity(0.3),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: saffron.withOpacity(0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: maroon, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "फोटो मार्गदर्शक सूचना",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: maroon,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildGuideline(
                    "चेहरा स्पष्ट दिसावा आणि मध्यभागी असावा",
                  ),
                  _buildGuideline(
                    "कॅमेऱ्याकडे थेट पाहा आणि चेहऱ्यावर साधी, शांत भावमुद्रा ठेवा",
                  ),
                  _buildGuideline(
                    "फोटो नेहमी योग्य प्रकाशात काढा",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: pickFromCamera,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: saffron,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.camera_alt, size: 24),
                    label: const Text(
                      "कॅमेरा",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: pickFromGallery,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white54,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.photo_library, size: 24),
                    label:
                    const Text(
                      "गॅलरी",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String? subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: maroon,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int? maxLength,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLength: maxLength,
        maxLines: maxLines,
        enabled: enabled,
        validator: (v) => v!.isEmpty ? "(आवश्यक)" : null,
        style: TextStyle(color: enabled ? Colors.black87 : Colors.grey),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: saffron),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: saffron, width: 2),
          ),
          filled: true,
          fillColor: Colors.white,
          counterText: "",
        ),
      ),
    );
  }

  Widget _buildGuideline(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade700,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
