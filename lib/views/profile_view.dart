import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/spell_controller.dart'; // 1. IMPORT SpellController

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  Color _getHouseColor(String house) {
    switch (house.toLowerCase()) {
      case 'gryffindor':
        return Colors.red[900]!;
      case 'slytherin':
        return Colors.green[800]!;
      case 'ravenclaw':
        return Colors.blue[900]!;
      case 'hufflepuff':
        return Colors.amber[700]!;
      default:
        return Colors.indigo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();
    // 2. TEMUKAN instance SpellController yang sedang aktif
    final SpellController spellController = Get.find<SpellController>();

    final List<String> houses = [
      'Gryffindor',
      'Slytherin',
      'Ravenclaw',
      'Hufflepuff',
    ];

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: Column(
            children: [
              const SizedBox(height: 10),
              // --- Avatar & Nama Pengguna ---
              Obx(
                () => CircleAvatar(
                  radius: 55,
                  backgroundColor: _getHouseColor(
                    authController.selectedHouse.value,
                  ).withOpacity(0.1),
                  child: Icon(
                    Icons.account_circle,
                    size: 100,
                    color: _getHouseColor(authController.selectedHouse.value),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Obx(
                () => Text(
                  authController.username.value.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
              Obx(
                () => Text(
                  '${authController.selectedHouse.value} Student',
                  style: TextStyle(
                    fontSize: 14,
                    color: _getHouseColor(authController.selectedHouse.value),
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 30),

              // --- BAGIAN PILIH ASRAMA ---
              Obx(
                () => _buildProfileCard(
                  title: 'Pilih Asrama Hogwarts',
                  icon: Icons.gavel,
                  color: _getHouseColor(authController.selectedHouse.value),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: authController.selectedHouse.value,
                        isExpanded: true,
                        icon: Icon(
                          Icons.arrow_drop_down,
                          color: _getHouseColor(
                            authController.selectedHouse.value,
                          ),
                        ),
                        items: houses.map((String house) {
                          return DropdownMenuItem<String>(
                            value: house,
                            child: Text(house),
                          );
                        }).toList(),
                        onChanged: (String? newValue) {
                          if (newValue != null) {
                            authController.selectedHouse.value = newValue;
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // --- Bagian Kesan ---
              _buildProfileCard(
                title: 'Kesan Belajar',
                icon: Icons.sentiment_satisfied_alt,
                color: Colors.amber[700]!,
                child: Obx(
                  () => Text(
                    authController.kesan.value,
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // --- Bagian Pesan ---
              _buildProfileCard(
                title: 'Pesan',
                icon: Icons.chat_bubble_outline,
                color: Colors.teal,
                child: Obx(
                  () => Text(
                    authController.pesan.value,
                    style: const TextStyle(fontSize: 14, height: 1.4),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // --- 🛠️ BAGIAN MANTRA FAVORIT (UPGRADED) ---
              _buildProfileCard(
                title: 'My Favorite Spells Collection',
                icon: Icons.auto_stories,
                color: Colors.purple,
                child: Obx(() {
                  // Berasumsi list favorit di controller-mu bernama 'favoriteSpells' atau 'spells.where(...)'
                  // Jika di SpellController menggunakan list terpisah, sesuaikan nama variabelnya.
                  final favSpells = spellController.spells
                      .where((s) => spellController.isFavorite(s.spell))
                      .toList();

                  if (favSpells.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        'Belum ada mantra favorit yang dipilih.',
                        style: TextStyle(
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    shrinkWrap:
                        true, // Wajib agar tidak error di dalam SingleChildScrollView
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: favSpells.length,
                    itemBuilder: (context, index) {
                      final spell = favSpells[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        color: const Color(0xFFF8F5FF),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: ListTile(
                          dense: true,
                          leading: const Icon(
                            Icons.bolt,
                            color: Colors.purpleAccent,
                          ),
                          title: Text(
                            spell.spell,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.purple,
                            ),
                          ),
                          subtitle: Text(spell.use),
                          trailing: IconButton(
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.redAccent,
                            ),
                            onPressed: () {
                              // Langsung hapus status favorit lewat controller
                              spellController.toggleFavorite(spell);
                            },
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard({
    required String title,
    required IconData icon,
    required Color color,
    required Widget child,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
            const Divider(height: 24, thickness: 1),
            child,
          ],
        ),
      ),
    );
  }
}
