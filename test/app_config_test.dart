import 'package:flutter_test/flutter_test.dart';
import 'package:pgos/core/config/app_config.dart';

void main() {
  group('parseAppFlavor', () {
    test('prod بأي حالة/مسافات = prod', () {
      expect(parseAppFlavor('prod'), AppFlavor.prod);
      expect(parseAppFlavor(' PROD '), AppFlavor.prod);
    });

    test('أي قيمة تانية (بما فيها الفراغ) = dev الافتراضي', () {
      expect(parseAppFlavor('dev'), AppFlavor.dev);
      expect(parseAppFlavor(''), AppFlavor.dev);
      expect(parseAppFlavor('staging'), AppFlavor.dev);
    });
  });

  group('flavorDefaultUrl', () {
    test('dev = مشروع teacher-app الحالي وprod = مشروع اوس الجديد', () {
      expect(
        flavorDefaultUrl(AppFlavor.dev),
        'https://qkwdyqocazwhojpyifbv.supabase.co',
      );
      expect(
        flavorDefaultUrl(AppFlavor.prod),
        'https://akmcnqthsloivdyqdcfn.supabase.co',
      );
    });
  });

  group('resolveSupabaseUrl', () {
    test('القيمة الصريحة تتجاوز افتراض الفلافيور دائمًا', () {
      expect(
        resolveSupabaseUrl(
          explicit: 'https://example.supabase.co',
          flavor: AppFlavor.prod,
        ),
        'https://example.supabase.co',
      );
    });

    test('بلا قيمة صريحة يقع على افتراض الفلافيور', () {
      expect(
        resolveSupabaseUrl(explicit: '', flavor: AppFlavor.dev),
        flavorDefaultUrl(AppFlavor.dev),
      );
      expect(
        resolveSupabaseUrl(explicit: '', flavor: AppFlavor.prod),
        flavorDefaultUrl(AppFlavor.prod),
      );
    });
  });

  group('AppConfig (بلا dart-define — بيئة الاختبار)', () {
    test('الفلافيور الافتراضي dev وعنوانه افتراض dev', () {
      expect(AppConfig.flavor, AppFlavor.dev);
      expect(AppConfig.supabaseUrl, flavorDefaultUrl(AppFlavor.dev));
    });

    test('بلا مفتاح = غير مهيأ (سلوك البناء الدخاني لم يتغير)', () {
      expect(AppConfig.supabaseAnonKey, isEmpty);
      expect(AppConfig.isConfigured, isFalse);
    });
  });
}
