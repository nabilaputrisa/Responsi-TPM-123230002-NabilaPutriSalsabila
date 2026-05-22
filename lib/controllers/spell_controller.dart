import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/spell_model.dart';
import '../main.dart';

class SpellController extends GetxController {
  var spells = <Spell>[].obs;
  var favoriteSpells = <Map<String, String>>[].obs;
  var isLoading = true.obs;

  // Menggunakan RxSet untuk memantau nama favorit secara real-time
  var favoritedNames = <String>{}.obs;

  final Box box = Hive.box('favorite_spells');

  @override
  void onInit() {
    fetchSpells();
    loadFavorites();
    super.onInit();
  }

  void fetchSpells() async {
    try {
      isLoading(true);
      var response = await http.get(
        Uri.parse('https://potterapi-fedeperin.vercel.app/en/spells'),
      );
      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        spells.value = data.map((json) => Spell.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching spells: $e");
    } finally {
      isLoading(false);
    }
  }

  void loadFavorites() {
    favoriteSpells.clear();
    favoritedNames.clear();

    for (var key in box.keys) {
      var value = box.get(key);
      if (value != null) {
        // Ambil string bersih tanpa spasi luar sebagai key pelacak
        String cleanKey = key.toString().trim();
        favoritedNames.add(cleanKey);

        if (value is Map) {
          favoriteSpells.add({
            'id': cleanKey,
            'spell': (value['spell'] ?? key).toString(),
            'use': (value['use'] ?? '').toString(),
          });
        } else {
          favoriteSpells.add({
            'id': cleanKey,
            'spell': value.toString(),
            'use': '',
          });
        }
      }
    }
  }

  bool isFavorite(String spellName) {
    return favoritedNames.contains(spellName.trim());
  }

  void toggleFavorite(Spell spell) {
    String targetKey = spell.spell.trim();

    if (box.containsKey(targetKey)) {
      box.delete(targetKey);
      favoritedNames.remove(targetKey);
      Get.snackbar(
        'Removed!',
        'Removed ${spell.spell} from Gallery.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );

      showImmediateNotification(spell.spell);
    } else {
      // Simpan menggunakan Key string yang bersih
      box.put(targetKey, {'spell': spell.spell, 'use': spell.use});
      favoritedNames.add(targetKey);
      Get.snackbar(
        'Added!',
        'Added ${spell.spell} to Gallery.',
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    }
    loadFavorites();
    spells.refresh();
  }

  void removeFavoriteFromView(String spellName) async {
    String targetKey = spellName.trim();
    box.delete(targetKey);
    favoritedNames.remove(targetKey);
    loadFavorites();
    spells.refresh();
    showImmediateNotification(spellName);
  }

  void showImmediateNotification(String spellName) async {
    try {
      dynamic androidPlatformChannelSpecifics =
          const AndroidNotificationDetails(
            'spell_id',
            'Spell Notifications',
            importance: Importance.max,
            priority: Priority.high,
          );
      dynamic platformChannelSpecifics = NotificationDetails(
        android: androidPlatformChannelSpecifics,
      );
      dynamic pluginDinamis = flutterLocalNotificationsPlugin;
      await pluginDinamis.show(
        0,
        'Spell Notification',
        'You deleted $spellName from your favorites List',
        platformChannelSpecifics,
      );
    } catch (e) {
      debugPrint("Notification Runtime Error: $e");
    }
  }
}
