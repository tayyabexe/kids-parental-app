import 'dart:async';

/// A tiny "behaviour subject": holds a value and replays it to new
/// listeners, then emits every change.
class FakeValue<T> {
  FakeValue(this._value);

  T _value;
  final StreamController<T> _controller = StreamController<T>.broadcast();

  T get value => _value;
  set value(T v) {
    _value = v;
    if (!_controller.isClosed) _controller.add(v);
  }

  void update(T Function(T) f) => value = f(_value);

  Stream<T> get stream async* {
    yield _value;
    yield* _controller.stream;
  }

  Future<void> close() => _controller.close();
}
