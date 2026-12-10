import 'api_exception.dart';

class NetworkException extends ApiException {
  const NetworkException([String message = 'Tidak ada koneksi internet.'])
    : super(message: message);
}
