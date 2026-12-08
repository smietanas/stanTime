const String appName = 'stanTime';
const String appVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: 'dev',
);
const String appBuildNumber = String.fromEnvironment(
  'APP_BUILD_NUMBER',
  defaultValue: '0',
);
