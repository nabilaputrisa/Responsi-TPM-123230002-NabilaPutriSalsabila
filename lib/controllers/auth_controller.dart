import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../views/login_view.dart';
// Silakan sesuaikan import ini dengan nama file view Buku milikmu yang baru
import '../views/house_view.dart';

class AuthController extends GetxController {
  var isLoggedIn = false.obs;
  late SharedPreferences prefs;

  // --- State Tambahan untuk Profil ---
  var username = ''.obs;
  var kesan =
      'Belajar Flutter dan API Harry Potter seru banget, bikin pusing tapi nagih!'
          .obs;
  var pesan =
      'Semoga proyek aplikasi loker dan tugas akhir kita semua lancar jaya.'
          .obs;
  var favoriteSpell = 'Expecto Patronum! ✨'.obs;
  // Tambahkan ini di dalam class AuthController bersama dengan variabel kesan/pesan:
  var selectedHouse = 'Gryffindor'.obs; // Default awal

  // Tambahkan fungsi untuk mengubah asrama jika dibutuhkan
  void updateHouse(String house) {
    selectedHouse.value = house;
  }

  @override
  void onInit() {
    super.onInit();
    checkLoginStatus();
  }

  void checkLoginStatus() async {
    prefs = await SharedPreferences.getInstance();
    isLoggedIn.value = prefs.getBool('isLoggedIn') ?? false;
    if (isLoggedIn.value) {
      // Ambil username yang tersimpan jika user sudah login sebelumnya
      username.value = prefs.getString('savedUsername') ?? 'Malfoy';
    }
  }

  void login(String inputUsername, String password) async {
    if (inputUsername == 'malfoy' && password == '123230002') {
      await prefs.setBool('isLoggedIn', true);
      await prefs.setString('savedUsername', inputUsername); // Simpan nama user

      isLoggedIn.value = true;
      username.value = inputUsername;

      // Diarahkan ke halaman Buku karena API-nya sudah diganti ke /books
      Get.offAll(() => HouseView());

      Get.snackbar(
        'Success!',
        'Welcome Back, $inputUsername!',
        backgroundColor: Colors.green,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    } else {
      Get.snackbar(
        'Failed!',
        'Invalid Username or Password.',
        backgroundColor: Colors.red,
        colorText: Colors.white,
        snackPosition: SnackPosition.TOP,
      );
    }
  }

  // Fungsi opsional jika nanti di halaman profil user ingin edit data mereka
  void updateProfile({
    required String newKesan,
    required String newPesan,
    required String newSpell,
  }) {
    kesan.value = newKesan;
    pesan.value = newPesan;
    favoriteSpell.value = newSpell;

    Get.snackbar(
      'Updated!',
      'Profil berhasil diperbarui.',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
    );
  }

  void logout() async {
    await prefs.setBool('isLoggedIn', false);
    await prefs.remove('savedUsername'); // Hapus session username
    isLoggedIn.value = false;

    Get.offAll(() => const LoginView());
    Get.snackbar(
      'Success!',
      'Logged out successfully.',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      snackPosition: SnackPosition.TOP,
    );
  }
}
