import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/spell_controller.dart';
import '../controllers/auth_controller.dart';
import 'favorite_spells_views.dart';

class SpellsView extends StatelessWidget {
  const SpellsView({super.key});

  @override
  Widget build(BuildContext context) {
    final spellController = Get.put(SpellController());
    final authController = Get.find<AuthController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Harry Potter Spells Gallery'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => authController.logout(),
          ),
        ],
      ),
      body: Obx(() {
        if (spellController.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView.builder(
          itemCount: spellController.spells.length,
          itemBuilder: (context, index) {
            final spell = spellController.spells[index];

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              color: const Color(0xFFF8F5FF),
              child: ListTile(
                leading: const Icon(Icons.book, color: Colors.black54),
                title: Text(
                  spell.spell,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(spell.use),
                // 🛠️ FIX DI SINI: Membungkus pencarian status dan UI ikon menggunakan Obx sekunder
                trailing: Obx(() {
                  final isFavNow = spellController.isFavorite(spell.spell);
                  return IconButton(
                    icon: Icon(
                      isFavNow ? Icons.favorite : Icons.favorite_border,
                      color: isFavNow ? Colors.red : Colors.black54,
                    ),
                    onPressed: () => spellController.toggleFavorite(spell),
                  );
                }),
              ),
            );
          },
        );
      }),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF3EFFF),
            minimumSize: const Size(double.infinity, 48),
          ),
          onPressed: () => Get.to(() => FavoriteSpellsView()),
          child: const Text(
            'Favorites',
            style: TextStyle(color: Colors.deepPurple),
          ),
        ),
      ),
    );
  }
}
