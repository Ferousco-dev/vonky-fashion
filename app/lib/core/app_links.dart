/// The page people scan or open to get Vonky on another device.
const downloadPage = String.fromEnvironment(
  'VONKY_PAGE',
  defaultValue: 'https://vonky.appmd.dev',
);
