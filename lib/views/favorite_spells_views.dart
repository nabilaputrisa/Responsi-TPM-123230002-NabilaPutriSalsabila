import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/spell_controller.dart';

class FavoriteSpellsView extends StatelessWidget {
  const FavoriteSpellsView({super.key});

  @override
  Widget build(BuildContext context) {
    final spellController = Get.find<SpellController>();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorite Spell')),
      body: Obx(() {
        if (spellController.favoriteSpells.isEmpty) {
          return const Center(child: Text('No Favorite Spells Added Yet.'));
        }
        return ListView.builder(
          itemCount: spellController.favoriteSpells.length,
          itemBuilder: (context, index) {
            final spell = spellController.favoriteSpells[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              color: const Color(0xFFF8F5FF),
              child: ListTile(
                leading: const Icon(Icons.book, color: Colors.black54),
                title: Text(
                  spell['spell']!,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(spell['use']!),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    spellController.removeFavoriteFromView(spell['spell']!);
                  },
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
