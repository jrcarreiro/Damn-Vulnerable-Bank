import 'networking/api_client.dart';
import 'storage/session_store.dart';

class AppScope {
  AppScope._();

  static final SessionStore store = SessionStore();
  static final ApiClient api = ApiClient(store);
}
