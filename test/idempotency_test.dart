import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:playshop_app/core/network/idempotency_interceptor.dart';

class _Capture extends RequestInterceptorHandler {
  RequestOptions? seen;
  @override
  void next(RequestOptions requestOptions) => seen = requestOptions;
}

void main() {
  final interceptor = IdempotencyInterceptor();

  test('POST reçoit une clé, GET non', () {
    final post = _Capture();
    interceptor.onRequest(RequestOptions(path: '/x', method: 'POST'), post);
    expect(post.seen!.headers[IdempotencyInterceptor.header], isNotNull);

    final get = _Capture();
    interceptor.onRequest(RequestOptions(path: '/x', method: 'GET'), get);
    expect(get.seen!.headers.containsKey(IdempotencyInterceptor.header), isFalse);
  });

  test('la clé fournie par l\'appelant est conservée (retry sûr)', () {
    final h = _Capture();
    interceptor.onRequest(
      RequestOptions(
        path: '/pay',
        method: 'POST',
        extra: {IdempotencyInterceptor.extraKey: 'abc'},
      ),
      h,
    );
    expect(h.seen!.headers[IdempotencyInterceptor.header], 'abc');
  });
}
