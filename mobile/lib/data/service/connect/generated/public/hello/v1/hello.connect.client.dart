//
//  Generated code. Do not modify.
//  source: public/hello/v1/hello.proto
//

import "package:connectrpc/connect.dart" as connect;
import "hello.pb.dart" as publichellov1hello;
import "hello.connect.spec.dart" as specs;

extension type HelloServiceClient (connect.Transport _transport) {
  Future<publichellov1hello.SayHelloResponse> sayHello(
    publichellov1hello.SayHelloRequest input, {
    connect.Headers? headers,
    connect.AbortSignal? signal,
    Function(connect.Headers)? onHeader,
    Function(connect.Headers)? onTrailer,
  }) {
    return connect.Client(_transport).unary(
      specs.HelloService.sayHello,
      input,
      signal: signal,
      headers: headers,
      onHeader: onHeader,
      onTrailer: onTrailer,
    );
  }
}
