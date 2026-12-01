import 'dart:developer';

import 'package:get/get.dart';
import 'package:netsales_dashboard/core/themes/app_motion.dart';
import 'package:netsales_dashboard/features/splash/domain/entities/boot_verification_unavailable_exception.dart';
import 'package:netsales_dashboard/features/splash/domain/usecases/determine_boot_destination_use_case.dart';
import 'package:netsales_dashboard/features/splash/domain/usecases/initialize_app_use_case.dart';

/// متحكم واجهة الإقلاع المسؤول عن تنسيق توقيت الظهور واتخاذ قرار التوجيه
///
/// يعتمد المعمارية النظيفة الصارمة (Strict Clean Architecture):
/// - خلو تام من أي تبعيات للبنية التحتية أو الخدمات المباشرة.
/// - التنسيق عبر حالات الاستخدام (Use Cases) المحقونة حصراً.
class SplashController extends GetxController {
  final InitializeAppUseCase initializeAppUseCase;
  final DetermineBootDestinationUseCase determineBootDestinationUseCase;

  SplashController({
    required this.initializeAppUseCase,
    required this.determineBootDestinationUseCase,
  });

  /// مدة ظهور شاشة الإقلاع الأدنى لضمان استمتاع المستخدم بالهوية البصرية وانسيابية الحركة
  static const Duration minSplashDuration = AppMotion.splashMinimum;

  bool _isDisposed = false;
  bool _infrastructureReady = false;

  final RxDouble progress = 0.0.obs;
  final RxString statusMessage = 'جارٍ تهيئة المنصة...'.obs;
  final RxBool isRetryableError = false.obs;
  final RxBool isRetrying = false.obs;
  final RxString retryMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    _bootstrapApp();
  }

  Future<void> _bootstrapApp() async {
    final stopwatch = Stopwatch()..start();
    try {
      progress.value = 0.18;
      statusMessage.value = 'تهيئة خدمات المنصة...';
      await initializeAppUseCase();
      _infrastructureReady = true;
      progress.value = 0.62;
      statusMessage.value = 'التحقق من الجلسة والصلاحيات...';
      final elapsed = stopwatch.elapsed;
      if (elapsed < minSplashDuration) {
        await Future<void>.delayed(minSplashDuration - elapsed);
      }
      await _navigateToBootDestination();
    } catch (error, stack) {
      _showRetryState(error, stack);
    }
  }

  Future<void> retryBoot() async {
    if (isRetrying.value || _isDisposed) return;
    isRetrying.value = true;
    progress.value = 0.12;
    statusMessage.value = 'إعادة تهيئة المنصة...';
    isRetryableError.value = false;
    try {
      if (!_infrastructureReady) {
        await initializeAppUseCase();
        _infrastructureReady = true;
      }
      await _navigateToBootDestination();
    } catch (error, stack) {
      _showRetryState(error, stack);
    } finally {
      isRetrying.value = false;
    }
  }

  Future<void> _navigateToBootDestination() async {
    if (_isDisposed) return;
    progress.value = 0.88;
    statusMessage.value = 'تحديد مساحة العمل المناسبة...';
    final destination = await determineBootDestinationUseCase();
    if (_isDisposed) return;
    progress.value = 1.0;
    statusMessage.value = 'تم تجهيز NetSales';
    isRetryableError.value = false;
    log('🚀 [SplashController] Boot destination resolved: $destination');
    await Get.offNamed<void>(destination);
  }

  void _showRetryState(Object error, StackTrace stack) {
    log('❌ [SplashController] Boot verification failed.', stackTrace: stack);
    progress.value = 0.0;
    retryMessage.value = error is BootVerificationUnavailableException
        ? error.toString()
        : 'تعذر إكمال تهيئة التطبيق. تحقق من الاتصال ثم أعد المحاولة.';
    statusMessage.value = retryMessage.value;
    isRetryableError.value = true;
  }

  @override
  void onClose() {
    _isDisposed = true;
    super.onClose();
  }
}
