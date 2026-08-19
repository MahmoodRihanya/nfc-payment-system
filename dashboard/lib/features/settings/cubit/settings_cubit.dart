import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_endpoints.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit() : super(const SettingsLoaded(electronicTopupEnabled: false));

  /// ملاحظة: ما في endpoint موثّق لجلب الحالة الحالية (بس PATCH لتغييرها)،
  /// فبنبدأ افتراضياً بـ false ونحدّثها محلياً بعد كل تبديل ناجح.
  Future<void> toggleElectronicTopup(bool enabled) async {
    try {
      await ApiClient.instance.patch(
        ApiEndpoints.electronicTopupSettings,
        data: {'enabled': enabled},
      );
      emit(SettingsLoaded(electronicTopupEnabled: enabled));
    } on ApiException catch (e) {
      emit(SettingsError(e.message));
    }
  }
}
