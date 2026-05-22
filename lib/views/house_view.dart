import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/house_controller.dart';
import '../models/house_model.dart';
import 'profile_view.dart';
import 'spells_view.dart';

class HouseView extends StatelessWidget {
  HouseView({super.key});

  // 0 = Menu Utama (Cards), 1 = Houses Grid, 2 = Spells, 3 = Profile
  final RxInt _currentTab = 0.obs;

  Color _getHouseThemeColor(String houseName) {
    switch (houseName.toLowerCase()) {
      case 'gryffindor':
        return Colors.red[900]!;
      case 'slytherin':
        return Colors.green[850]!;
      case 'ravenclaw':
        return Colors.blue[900]!;
      case 'hufflepuff':
        return Colors.amber[700]!;
      default:
        return Colors.grey[800]!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final HouseController houseController = Get.put(HouseController());

    return Obx(() {
      // Menentukan AppBar secara dinamis berdasarkan halaman aktif
      return Scaffold(
        appBar: AppBar(
          title: Text(
            _currentTab.value == 1
                ? 'HOGWARTS HOUSES'
                : _currentTab.value == 2
                ? 'HOGWARTS SPELLS'
                : _currentTab.value == 3
                ? 'STUDENT PROFILE'
                : 'HOGWARTS MENU',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: Colors.transparent,
          foregroundColor: Colors.blue[800],
          // Tampilkan tombol back jika sedang tidak di menu utama (index 0)
          leading: _currentTab.value != 0
              ? IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => _currentTab.value = 0, // Balik ke menu utama
                )
              : null,
        ),
        // Menampilkan halaman berdasarkan index aktif
        body: _buildBody(houseController),
      );
    });
  }

  // --- LOGIKA PEMILIHAN HALAMAN ---
  Widget _buildBody(HouseController houseController) {
    switch (_currentTab.value) {
      case 1:
        return _buildHousesGrid(houseController);
      case 2:
        return SpellsView();
      case 3:
        return ProfileView();
      default:
        return _buildMainMenu();
    }
  }

  // --- TAMPILAN MENU UTAMA (CARD / GRID VIEW) ---
  Widget _buildMainMenu() {
    return GridView.count(
      crossAxisCount: 2,
      padding: const EdgeInsets.all(24.0),
      crossAxisSpacing: 20,
      mainAxisSpacing: 20,
      children: [
        _buildMenuCard(
          icon: Icons.shield,
          label: 'Houses',
          color: Colors.indigo,
          onTap: () => _currentTab.value = 1,
        ),
        _buildMenuCard(
          icon: Icons.auto_fix_high,
          label: 'Spells',
          color: Colors.purple,
          onTap: () => _currentTab.value = 2,
        ),
        _buildMenuCard(
          icon: Icons.person_rounded,
          label: 'Profile',
          color: Colors.teal,
          onTap: () => _currentTab.value = 3,
        ),
      ],
    );
  }

  // --- COMPONENT TEMPLATE UNTUK CARD MENU ---
  Widget _buildMenuCard({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 6,
        shadowColor: color.withOpacity(0.3),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [color.withOpacity(0.8), color],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 50, color: Colors.white),
              const SizedBox(height: 12),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- KONTEN UTAMA GRID ASRAMA (LOGIKA BAWAAN KAMU) ---
  Widget _buildHousesGrid(HouseController houseController) {
    if (houseController.isLoading.value) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.indigo),
      );
    }

    if (houseController.houses.isEmpty) {
      return const Center(
        child: Text('Gagal memuat data asrama. Periksa koneksi internet Anda.'),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.75,
      ),
      itemCount: houseController.houses.length,
      itemBuilder: (context, index) {
        final HouseModel house = houseController.houses[index];
        final Color accentColor = _getHouseThemeColor(house.house);

        return GestureDetector(
          onTap: () => _showHouseDetailDialog(context, house, accentColor),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, accentColor.withOpacity(0.05)],
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Image.network(
                        house.image,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            Icons.shield,
                            size: 60,
                            color: accentColor,
                          );
                        },
                      ),
                    ),
                  ),
                  Text(
                    house.house,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: accentColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    house.animal,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // --- POPUP DETAIL DIALOG SAAT KARTU ASRAMA DIKLIK ---
  void _showHouseDetailDialog(
    BuildContext context,
    HouseModel house,
    Color themeColor,
  ) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.network(
                  house.image,
                  height: 140,
                  errorBuilder: (context, error, stackTrace) =>
                      Icon(Icons.shield, size: 100, color: themeColor),
                ),
                const SizedBox(height: 16),
                Text(
                  house.house.toUpperCase(),
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: themeColor,
                    letterSpacing: 1.1,
                  ),
                ),
                const Divider(thickness: 1.5, height: 24),
                _buildDetailRow(Icons.person_pin, 'Founder', house.founder),
                const SizedBox(height: 12),
                _buildDetailRow(Icons.pets, 'Animal Mascot', house.animal),
                const SizedBox(height: 12),
                _buildDetailRow(
                  Icons.palette,
                  'House Colors',
                  house.colors.join(', '),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: themeColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    onPressed: () => Get.back(),
                    child: const Text(
                      'Close',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[500],
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[800],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
