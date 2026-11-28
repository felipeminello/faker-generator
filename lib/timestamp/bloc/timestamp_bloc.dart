import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/timestamp_model.dart';
import '../data/timestamp_repository.dart';

part 'timestamp_event.dart';
part 'timestamp_state.dart';

/// Mediates between the timestamp converter UI and the
/// [TimestampRepository].
///
/// Like the cron editor, every change is converted right away. While the
/// page is on screen a clock ticks, so the current time and "há 5 segundos"
/// stay true; it checks [tick] times a second but only emits when the
/// second changes.
class TimestampBloc extends Bloc<TimestampEvent, TimestampState> {
  TimestampBloc(
    this._repository, {
    this.tick = const Duration(milliseconds: 250),
  }) : super(const TimestampState()) {
    on<TimestampInputChanged>(_onInputChanged);
    on<TimestampZoneChanged>(_onZoneChanged);
    on<TimestampNowRequested>(_onNowRequested);
    on<TimestampDatePicked>(_onDatePicked);
    on<TimestampCleared>(_onCleared);
    on<TimestampClockStarted>(_onClockStarted);
    on<TimestampClockStopped>(_onClockStopped);
    on<TimestampTicked>(_onTicked);
  }

  final TimestampRepository _repository;

  /// How often the clock is checked.
  final Duration tick;

  Timer? _timer;

  void _onInputChanged(
    TimestampInputChanged event,
    Emitter<TimestampState> emit,
  ) {
    if (event.input == state.input) return;
    emit(_convert(event.input, state.zone));
  }

  void _onZoneChanged(
    TimestampZoneChanged event,
    Emitter<TimestampState> emit,
  ) {
    emit(_convert(state.input, event.zone));
  }

  void _onNowRequested(
    TimestampNowRequested event,
    Emitter<TimestampState> emit,
  ) {
    emit(_convert('${_repository.now().seconds}', state.zone));
  }

  void _onDatePicked(TimestampDatePicked event, Emitter<TimestampState> emit) {
    // The picker shows the local clock, so the date is read in it.
    emit(_convert(_repository.inputFor(event.wallTime), TimestampZone.local));
  }

  void _onCleared(TimestampCleared event, Emitter<TimestampState> emit) {
    emit(_convert('', state.zone));
  }

  void _onClockStarted(
    TimestampClockStarted event,
    Emitter<TimestampState> emit,
  ) {
    _timer?.cancel();
    _timer = Timer.periodic(tick, (_) {
      if (!isClosed) add(const TimestampTicked());
    });
    emit(_convert(state.input, state.zone));
  }

  void _onClockStopped(
    TimestampClockStopped event,
    Emitter<TimestampState> emit,
  ) {
    _timer?.cancel();
    _timer = null;
  }

  void _onTicked(TimestampTicked event, Emitter<TimestampState> emit) {
    final now = _repository.now();
    if (now == state.now) return;
    emit(_convert(state.input, state.zone, now));
  }

  /// The state for [input] read in [zone], at [now] (the clock's, by
  /// default).
  TimestampState _convert(
    String input,
    TimestampZone zone, [
    TimestampNow? now,
  ]) {
    now ??= _repository.now();
    if (input.trim().isEmpty) {
      return TimestampState(input: input, zone: zone, now: now);
    }

    try {
      return TimestampState(
        input: input,
        zone: zone,
        now: now,
        timestamp: _repository.convert(input, zone: zone, now: now.instant),
      );
    } on TimestampFormatException catch (error) {
      return TimestampState(input: input, zone: zone, now: now, error: error);
    }
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
