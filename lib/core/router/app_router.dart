import 'package:candidate_crud_refactor/core/router/routes.dart';
import 'package:candidate_crud_refactor/data/repository/customer_repository.dart';
import 'package:candidate_crud_refactor/data/service/fake_api.dart';
import 'package:candidate_crud_refactor/screens/auth/login_screen.dart';
import 'package:candidate_crud_refactor/screens/customer/details/customer_detail_controller.dart';
import 'package:candidate_crud_refactor/screens/customer/details/customer_detail_screen.dart';
import 'package:candidate_crud_refactor/screens/customer/form/customer_form_controller.dart';
import 'package:candidate_crud_refactor/screens/customer/list/customer_list_controller.dart';
import 'package:candidate_crud_refactor/screens/customer/list/customers_list_screen.dart';
import 'package:candidate_crud_refactor/screens/splash/splash_screen.dart';
import 'package:go_router/go_router.dart';

import '../../screens/customer/form/customer_form_screen.dart';
import '../../screens/settings/settings_screen.dart';

class AppRouter {
  static final fakeApi = FakeApi();
  static final customerRepository = CustomerRepository(fakeApi);
  static final customerListController =
      CustomerListController(customerRepository);
  static final customerDetailController =
      CustomerDetailController(customerRepository);
  static final customerFormController =
      CustomerFormController(customerRepository);

  static final router = GoRouter(
    initialLocation: RoutePaths.splash,
    routes: [
      GoRoute(
          path: RoutePaths.splash,
          name: RouteNames.splash,
          builder: (context, state) => const SplashScreen()),
      GoRoute(
          path: RoutePaths.login,
          name: RouteNames.login,
          builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: RoutePaths.customersList,
        name: RouteNames.customersList,
        builder: (context, state) => CustomersListScreen(
          controller: customerListController,
        ),
      ),
      GoRoute(
        path: RoutePaths.customerDetails,
        name: RouteNames.customerDetails,
        builder: (context, state) => CustomerDetailScreen(
            controller: customerDetailController,
            id: state.extra as String? ?? ''),
      ),
      GoRoute(
        path: RoutePaths.customerForm,
        name: RouteNames.customerForm,
        builder: (context, state) => CustomerFormScreen(
          controller: customerFormController,
        ),
      ),
      GoRoute(
          path: RoutePaths.settings,
          name: RouteNames.settings,
          builder: (context, state) => const SettingsScreen()),
    ],
  );
}
