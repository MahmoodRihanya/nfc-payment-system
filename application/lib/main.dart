import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/storage/secure_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/cubit/auth_cubit.dart';
import 'features/auth/cubit/auth_state.dart';
import 'features/auth/view/login_screen.dart';
import 'features/balance_inquiry/view/balance_inquiry_screen.dart';
import 'features/cashier_scan/view/cashier_scan_screen.dart';
import 'features/onboarding/view/role_selection_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // لازم يخلص قبل أي طلب شبكة — عنوان السيرفر (BASE_URL) بيُقرأ من هالملف
  await dotenv.load(fileName: '.env');
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'نظام بطاقات الدفع',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // إجبار اتجاه RTL بشكل ثابت بغض النظر عن لغة نظام الجهاز
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const _AppEntry(),
    );
  }
}

/// أول طبقة توجيه — تقرر هل نعرض شاشة اختيار الدور (أول مرة بس)،
/// أو نروح مباشرة لتجربة الزبون (استعلام رصيد بدون حساب)،
/// أو تجربة الموظف (تسجيل دخول + شاشة المسح).
class _AppEntry extends StatefulWidget {
  const _AppEntry();

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  String? _userType;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserType();
  }

  Future<void> _loadUserType() async {
    final type = await SecureStorage.instance.getUserType();
    if (mounted) {
      setState(() {
        _userType = type;
        _isLoading = false;
      });
    }
  }

  Future<void> _switchRole() async {
    await SecureStorage.instance.clearUserType();
    if (mounted) setState(() => _userType = null);
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_userType == null) {
      return RoleSelectionScreen(
        onSelected: () => setState(() {
          // إعادة القراءة بعد الاختيار
          _loadUserType();
        }),
      );
    }

    if (_userType == 'customer') {
      return BalanceInquiryScreen(onSwitchRole: _switchRole);
    }

    // 'employee'
    return BlocProvider(
      create: (_) => AuthCubit(),
      child: _EmployeeRootRouter(onSwitchRole: _switchRole),
    );
  }
}

/// توجيه الموظف حسب حالة تسجيل الدخول:
/// - لسا عم يتحقق -> شاشة تحميل
/// - غير مسجل دخول -> شاشة تسجيل الدخول
/// - مسجل دخول -> شاشة مسح البطاقة
class _EmployeeRootRouter extends StatelessWidget {
  final VoidCallback onSwitchRole;

  const _EmployeeRootRouter({required this.onSwitchRole});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthSessionExpired) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('انتهت صلاحية الجلسة، الرجاء تسجيل الدخول مجدداً'),
              backgroundColor: Colors.orange,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is AuthInitial || state is AuthLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is AuthAuthenticated) {
          return const CashierScanScreen();
        }
        // AuthUnauthenticated أو AuthError أو AuthSessionExpired
        return LoginScreen(onSwitchRole: onSwitchRole);
      },
    );
  }
}
