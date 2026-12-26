import 'dart:async';

extension SwitchMap<T> on Stream<T> {
  /// Like `asyncExpand`, but cancels the previous inner stream as soon as a
  /// new outer value arrives.
  Stream<R> switchMap<R>(Stream<R> Function(T) mapper) {
    late StreamController<R> out;
    StreamSubscription<T>? outer;
    StreamSubscription<R>? inner;
    var outerDone = false;
    out = StreamController<R>(
      onListen: () {
        outer = listen((v) {
          inner?.cancel();
          inner = mapper(v).listen(out.add, onError: out.addError, onDone: () {
            inner = null;
            if (outerDone) out.close();
          });
        }, onError: out.addError, onDone: () {
          outerDone = true;
          if (inner == null) out.close();
        });
      },
      onPause: () {
        outer?.pause();
        inner?.pause();
      },
      onResume: () {
        outer?.resume();
        inner?.resume();
      },
      onCancel: () async {
        await inner?.cancel();
        await outer?.cancel();
      },
    );
    return out.stream;
  }
}
