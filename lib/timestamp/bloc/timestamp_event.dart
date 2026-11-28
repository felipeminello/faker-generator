part of 'timestamp_bloc.dart';

/// Events accepted by [TimestampBloc].
sealed class TimestampEvent {
  const TimestampEvent();
}

/// The text field was edited, pasted into, or filled from an example.
class TimestampInputChanged extends TimestampEvent {
  const TimestampInputChanged(this.input);

  final String input;
}

/// A different zone was chosen for a date typed without an offset.
class TimestampZoneChanged extends TimestampEvent {
  const TimestampZoneChanged(this.zone);

  final TimestampZone zone;
}

/// "Agora": converts the current time, in seconds.
class TimestampNowRequested extends TimestampEvent {
  const TimestampNowRequested();
}

/// A date and time were picked on the local clock.
class TimestampDatePicked extends TimestampEvent {
  const TimestampDatePicked(this.wallTime);

  final DateTime wallTime;
}

/// Clears the text field.
class TimestampCleared extends TimestampEvent {
  const TimestampCleared();
}

/// The page is on screen: the clock starts ticking.
class TimestampClockStarted extends TimestampEvent {
  const TimestampClockStarted();
}

/// The page left the screen: the clock stops.
class TimestampClockStopped extends TimestampEvent {
  const TimestampClockStopped();
}

/// The clock ticked: refreshes the current time and the relative one.
class TimestampTicked extends TimestampEvent {
  const TimestampTicked();
}
