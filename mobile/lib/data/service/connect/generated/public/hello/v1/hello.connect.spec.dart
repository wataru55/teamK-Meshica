//
//  Generated code. Do not modify.
//  source: public/hello/v1/hello.proto
//

import "package:connectrpc/connect.dart" as connect;
import "hello.pb.dart" as publichellov1hello;

abstract final class HelloService {
  /// Fully-qualified name of the HelloService service.
  static const name = 'public.hello.v1.HelloService';

  static const sayHello = connect.Spec(
    '/$name/SayHello',
    connect.StreamType.unary,
    publichellov1hello.SayHelloRequest.new,
    publichellov1hello.SayHelloResponse.new,
  );
}
