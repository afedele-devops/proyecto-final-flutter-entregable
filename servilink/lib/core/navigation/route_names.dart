abstract final class RouteNames {
  // Authentication
  static const splash = '/';
  static const login = '/login';
  static const forgotPassword = '/login/forgot-password';
  static const resetPassword = '/login/reset-password';
  static const registerClient = '/register/client';
  static const registerProvider = '/register/provider';
  // Client Routes
  static const clientHome = '/client/home';
  static const clientProviders = '/client/providers';
  static const clientContractedHistory = '/client/contracted-history';
  static const clientProviderDetail = '/client/providers/detail';
  static const clientProviderReviews = '/client/providers/reviews';
  static const clientCreateServiceOrder = '/client/service-orders/create';
  static const clientServiceOrders = '/client/service-orders';
  static const clientServiceOrderDetail = '/client/service-orders/detail';
  static const clientRateServiceOrder = '/client/service-orders/rate';
  static const clientProfile = '/client/profile';
  // Provider Routes
  static const providerHome = '/provider/home';
  static const providerServiceOrders = '/provider/service-orders';
  static const providerServiceOrderDetail = '/provider/service-orders/detail';
  static const providerHistory = '/provider/history';
  static const providerProfile = '/provider/profile';
  static const providerRatings = '/provider/ratings';
}
