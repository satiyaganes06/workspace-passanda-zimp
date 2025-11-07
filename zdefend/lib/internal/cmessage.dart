import 'dart:ffi';

final class CMessage extends Struct {
  @Int64()
  external int id;

  @Int64()
  external int pointer;
}
