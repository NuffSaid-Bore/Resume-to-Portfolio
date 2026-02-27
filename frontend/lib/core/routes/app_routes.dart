class AppRoutes {
  // Public routes (accessible only when NOT logged in)
  static const publicOnly = {
    '/app/auth/login',
    '/app/auth/signup',
  };

  // Public routes (accessible by everyone)
  static const alwaysPublic = {
  '/app/welcome',
  '/app/auth/password-reset',
  '/app/auth/password-reset/confirm',
};


  static bool isPasswordResetConfirm(String location) =>
      location.startsWith('/app/auth/password-reset/confirm');

  static bool isAdminRoute(String location) =>
      location.startsWith('/app/admin/dashboard');
}