import 'package:flutter/material.dart';
import 'package:marquee/marquee.dart';
import '../services/token_service.dart';
import 'mobile_login_screen.dart';

const saffron = Color(0xFFFF9800);
const creamBg = Color(0xFFFFF8ED);
const softYellow = Color(0xFFFFE9B5);
const maroon = Color(0xFF8B1E1E);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: creamBg,

      appBar: AppBar(
        backgroundColor: saffron,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: Image.asset("assets/images/lv.png", height: 32),
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        // title: const Text(
        //   "स्वानंद अध्यात्म ज्ञानपीठ",
        //   style: TextStyle(fontWeight: FontWeight.w600),
        // ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await TokenService.logout();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const mobile_login_screen()),
              );
            },
          )
        ],
      ),

      drawer: _buildDrawer(context),

      body: Column(

        children:
        [


          // 🌸 Calm Scrolling Mantra
          Container(

            height: 36,
            color: Colors.white,
            child: Marquee(
              text: "🌸🙏 जय जय राम कृष्ण हरी 🙏     ",
              style: const TextStyle(
                fontSize: 14,
                color: maroon,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // 🟡 Guru Message / Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GestureDetector(
              onTap: () {

              },
              child: Container(
                height: 200,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 5,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.asset(
                          "assets/images/lv.png", // Use a devotional banner image
                          fit: BoxFit.fill,
                        ),
                      ),

                      Positioned(
                        bottom: 14,
                        left: 14,
                        right: 14,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.92),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Text(
                            "सद्गुरूंचा संदेश",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: maroon,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),


          const SizedBox(height: 20),

          // 🟨 Devotional Grid
          Expanded(
            child: GridView.count(
              padding: const EdgeInsets.all(16),
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.85,
              children: [
                _imageCard("assets/images/lv.png", "ग्रंथ वाचन", () {}),
                _imageCard("assets/images/events.jpg", "कार्यक्रम", () {}),
                _imageCard("assets/images/pravachan.jpg", "प्रवचन", () {}),
                _imageCard("assets/images/bhajan.jpg", "भजन", () {}),
              ],
            ),
          ),

        ],
      ),
    );
  }

  // 📦 Grid Card (Image + Title + Click)
  // Widget _homeCard(BuildContext context, String image, String title) {
  //   return InkWell(
  //     onTap: () {
  //       // TODO: Navigate to new screen
  //     },
  //     child: Container(
  //       decoration: BoxDecoration(
  //         color: softYellow,
  //         borderRadius: BorderRadius.circular(20),
  //         boxShadow: const [
  //           BoxShadow(
  //             color: Colors.black12,
  //             blurRadius: 4,
  //             offset: Offset(0, 2),
  //           )
  //         ],
  //       ),
  //       child: Column(
  //         mainAxisAlignment: MainAxisAlignment.center,
  //         children: [
  //           Image.asset(image, height: 60),
  //           const SizedBox(height: 10),
  //           Text(
  //             title,
  //             style: const TextStyle(
  //               fontWeight: FontWeight.w600,
  //               fontSize: 14,
  //               color: maroon,
  //             ),
  //           ),
  //         ],
  //       ),
  //     ),
  //   );
  // }
  Widget _imageCard(String image, String title, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 3,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  image,
                  fit: BoxFit.cover,
                ),
              ),

              // White title strip (like reference image)
              Positioned(
                bottom: 12,
                left: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.92),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: maroon,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 📱 Drawer (User + Share + Rate)
  Drawer _buildDrawer(BuildContext context) {
    return Drawer(
      child: Column(
        children: [
          Container(
            color: saffron,
            padding: const EdgeInsets.symmetric(vertical: 30),
            width: double.infinity,
            child: Column(
              children: [
                Image.asset("assets/images/lv.png", height: 80),
                const SizedBox(height: 8),
                const Text(
                  "भक्त प्रोफाइल",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ],
            ),
          ),

          ListTile(
            leading: const Icon(Icons.person),
            title: const Text("माझी माहिती"),
            onTap: () {},
          ),

          ListTile(
            leading: const Icon(Icons.share),
            title: const Text("अ‍ॅप शेअर करा"),
            onTap: () {},
          ),

          ListTile(
            leading: const Icon(Icons.star),
            title: const Text("रेट करा"),
            onTap: () {},
          ),

          const Spacer(),

          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Text("Version 2.0.0"),
          ),
        ],
      ),
    );

  }
}
