import 'package:business_fortune/models/magazine_detail_controller.dart';
import 'package:business_fortune/service/magazine_detail_service.dart';
import 'package:get/get.dart';

class MagazineDetailsController extends GetxController {
  final MagazineService service = MagazineService();

  final Rxn<MagazineDetails> magazine = Rxn<MagazineDetails>();
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  Future<void> fetchMagazineDetails(String profileId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      magazine.value = await service.getMagazineDetails(profileId: profileId);
    } catch (e) {
      errorMessage.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading.value = false;
    }
  }
}
