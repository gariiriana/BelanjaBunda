abstract class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Terjadi kesalahan pada server.']);
}

class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Autentikasi gagal. Silakan coba lagi.']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Gagal memuat cache lokal.']);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Koneksi internet terputus.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
