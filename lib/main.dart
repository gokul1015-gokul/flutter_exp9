import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const UpdateFirestoreApp());
}

class UpdateFirestoreApp extends StatelessWidget {
  const UpdateFirestoreApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Update Firestore Podcast",
      debugShowCheckedModeBanner: false,
      home: UpdatePodcastPage(),
    );
  }
}

class UpdatePodcastPage extends StatefulWidget {
  @override
  _UpdatePodcastPageState createState() => _UpdatePodcastPageState();
}

class _UpdatePodcastPageState extends State<UpdatePodcastPage> {
  final TextEditingController searchController = TextEditingController();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController authorController = TextEditingController();
  final TextEditingController yearController = TextEditingController();
  final TextEditingController urlController = TextEditingController();

  String? docId;
  bool loading = false;
  bool showFields = false;

  // ✅ SEARCH FUNCTION
  Future<void> searchPodcast() async {
    String searchName = searchController.text.trim();

    if (searchName.isEmpty) return;

    setState(() {
      loading = true;
      showFields = false;
      docId = null;
    });

    try {
      QuerySnapshot snapshot = await FirebaseFirestore.instance
          .collection("podcast_ex9")
          .where("name", isEqualTo: searchName)
          .get();

      if (snapshot.docs.isNotEmpty) {
        var data = snapshot.docs.first.data() as Map<String, dynamic>;
        docId = snapshot.docs.first.id;

        nameController.text = data["name"];
        authorController.text = data["author"];
        yearController.text = data["year"];
        urlController.text = data["url"];

        setState(() => showFields = true);
      } else {
        setState(() => showFields = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("No song found")),
        );
      }
    } catch (e) {
      print("Error: $e");
    }

    setState(() => loading = false);
  }

  // ✅ UPDATE FUNCTION
  Future<void> updatePodcast() async {
    if (docId == null) return;

    try {
      await FirebaseFirestore.instance
          .collection("podcast_ex9")
          .doc(docId)
          .update({
        "name": nameController.text.trim(),
        "author": authorController.text.trim(),
        "year": yearController.text.trim(),
        "url": urlController.text.trim(),
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Podcast updated successfully ✅")),
      );
    } catch (e) {
      print("Update Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff3f6fa),
      appBar: AppBar(
        title: const Text("🎧 Update Podcast (Firestore)"),
        backgroundColor: Colors.deepPurpleAccent,
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ✅ Search TextField
            TextField(
              controller: searchController,
              decoration: InputDecoration(
                labelText: "Enter Song Name to Search",
                filled: true,
                fillColor: Colors.white,
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // ✅ Search Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: searchPodcast,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurpleAccent,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text("Search", style: TextStyle(fontSize: 16)),
              ),
            ),

            const SizedBox(height: 20),

            if (loading) const CircularProgressIndicator(),

            // ✅ Show result editing fields if found
            if (showFields)
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      buildTextField(nameController, "Song Name", Icons.music_note),
                      const SizedBox(height: 12),

                      buildTextField(authorController, "Author", Icons.person),
                      const SizedBox(height: 12),

                      buildTextField(yearController, "Year", Icons.calendar_today),
                      const SizedBox(height: 12),

                      buildTextField(urlController, "URL", Icons.link),

                      const SizedBox(height: 20),

                      // ✅ Update Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: updatePodcast,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child:
                              const Text("Update Podcast ✅", style: TextStyle(fontSize: 16)),
                        ),
                      ),
                    ],
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }

  // ✅ REUSABLE TEXTFIELD BUILDER
  Widget buildTextField(
      TextEditingController controller, String label, IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: Colors.white,
        prefixIcon: Icon(icon),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
