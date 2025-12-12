import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../screens/login_screen.dart';
import '../screens/dashboard_screen.dart';

class AuthController extends GetxController {
  final SupabaseService _supabaseService = Get.find<SupabaseService>();
  
  final RxBool isLoading = false.obs;
  final RxString error = ''.obs;
  final Rx<User?> currentUser = Rx<User?>(null);
  final RxBool isAuthenticated = false.obs;
  
  @override
  void onInit() {
    super.onInit();
    
    // Set initial user
    currentUser.value = _supabaseService.getCurrentUser();
    isAuthenticated.value = currentUser.value != null;
    
    // Listen to auth state changes
    _supabaseService.authStateChanges().listen((AuthState state) {
      currentUser.value = state.session?.user;
      isAuthenticated.value = currentUser.value != null;
      
      if (isAuthenticated.value) {
        Get.offAll(() => DashboardScreen());
      } else {
        Get.offAll(() => LoginScreen());
      }
    });
  }
  
  Future<void> signUp(String email, String password) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final response = await _supabaseService.signUp(email, password);
      
      if (response?.user != null) {
        Get.snackbar(
          'Success',
          'Account created successfully! Please check your email for verification.',
          backgroundColor: Get.theme.colorScheme.primary,
          colorText: Get.theme.colorScheme.onPrimary,
        );
      }
      
    } catch (e) {
      error.value = e.toString();
      Get.snackbar(
        'Error',
        error.value,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> signIn(String email, String password) async {
    try {
      isLoading.value = true;
      error.value = '';
      
      final response = await _supabaseService.signIn(email, password);
      
      if (response?.user != null) {
        Get.snackbar(
          'Success',
          'Welcome back!',
          backgroundColor: Get.theme.colorScheme.primary,
          colorText: Get.theme.colorScheme.onPrimary,
        );
      }
      
    } catch (e) {
      error.value = e.toString();
      Get.snackbar(
        'Error',
        error.value,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  Future<void> signOut() async {
    try {
      isLoading.value = true;
      error.value = '';
      
      await _supabaseService.signOut();
      
      Get.snackbar(
        'Success',
        'Signed out successfully',
        backgroundColor: Get.theme.colorScheme.primary,
        colorText: Get.theme.colorScheme.onPrimary,
      );
      
    } catch (e) {
      error.value = e.toString();
      Get.snackbar(
        'Error',
        error.value,
        backgroundColor: Get.theme.colorScheme.error,
        colorText: Get.theme.colorScheme.onError,
      );
    } finally {
      isLoading.value = false;
    }
  }
  
  void clearError() {
    error.value = '';
  }
}