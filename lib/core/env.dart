abstract final class Env {
  static const host = String.fromEnvironment(
    'API_HOST',
    defaultValue: '6b0eb0189c7de9cee406ae7a.mockapi.io',
  );
  static const booksHost = String.fromEnvironment(
    'BOOKS_HOST',
    defaultValue: 'openlibrary.org',
  );
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
