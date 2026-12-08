import 'package:business_fortune/models/featured_company_detail_model.dart';
import 'package:business_fortune/service/magazine_profile_service.dart';
import 'package:get/get.dart';

class MagazineProfileController extends GetxController {
  final String profileId;

  MagazineProfileController({required this.profileId});
  final MagazineProfileService _service = MagazineProfileService();

  final Rxn<MagazineProfile> profile = Rxn<MagazineProfile>();

  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      profile.value = await _service.fetchProfile(profileId);
    } catch (e) {
      errorMessage.value = e.toString();
    } finally {
      isLoading.value = false;
    }
  }
}
