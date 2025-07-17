import 'package:get/get.dart';
import 'package:thamra/utils/app_images.dart';

class OnboardingController extends GetxController {
  var currentPage = 0.obs;

  final List<Map<String, String>> onboardingScreenData = [
    {
      'title': 'ثمرة ليست مجرد تطبيق ملخصات... بل بوابتك نحو التغيير الحقيقي',
      'subtitle':
          'المعرفة الحقيقية لا تتوقف عند القراءة، بل تبدأ عند التطبيق! في ثمرة، نحول الأفكار العميقة إلى خطوات عملية يمكنك تنفيذها فوًرا في حياتك.',
      'imagePath': AppImages.firstOnboarding,
    },
    {
      'title': 'المعرفة وحدها لا تغيّر شيئًا',
      'subtitle':
          'كم من معلومة قرأتها ولم تغيّر في حياتك شيئًا؟
في ثمرة، كل ملخص يتحوّل إلى خطوات فعلية تضيفها إلى يومك وتبدأ بالتنفيذ فورًا.',
      'imagePath': AppImages.secondOnboarding,
    },
    {
      'title': 'تعلم الموضوعات خطوة بخطوة من خالل الباقات الذكية!',
      'subtitle':
          'كل كتاب مصمّم لمعالجة مشكلة واحدة بدقة، بخطوات عملية واضحة.
أما التحديات الكبرى؟ فنواجهها من خلال مسارات تعليمية منظّمة تبني مهاراتك تدريجيًا حتى الإتقان.',
      'imagePath': AppImages.thirdOnboarding,
    },


     {
      'title': 'تعلم مستمر... فرص جديدة للنمو أسبوعًيا!',
      'subtitle':
          'مع ملخصات وتحديثات أسبوعية، لديك دائًما شيء جديد لاكتشافه! تابع رحلتك، طّبق الأفكار، واستمر في تطوير ذاتك بلا حدود.',
      'imagePath': AppImages.thirdOnboarding,
    },
  ];
}
