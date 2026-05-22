import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../models/house_model.dart';

class HouseController extends GetxController {
  var houses = <HouseModel>[].obs;
  var isLoading = true.obs;

  @override
  void onInit() {
    fetchHouses();
    super.onInit();
  }

  void fetchHouses() async {
    try {
      isLoading(true);
      var response = await http.get(
        Uri.parse('https://potterapi-fedeperin.vercel.app/en/houses'),
      );

      if (response.statusCode == 200) {
        List<dynamic> data = json.decode(response.body);
        houses.value = data.map((json) => HouseModel.fromJson(json)).toList();
      }
    } catch (e) {
      print("Error fetching houses: $e");
    } finally {
      isLoading(false);
    }
  }
}
