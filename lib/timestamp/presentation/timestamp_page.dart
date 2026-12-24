import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/timestamp_bloc.dart';
import 'timestamp_view.dart';

/// Presentation page for the timestamp converter.
///
/// The clock only ticks while the page is on screen: it starts here and
/// stops when the user switches tools (the Bloc itself outlives the page).
class TimestampPage extends StatefulWidget {
  const TimestampPage({super.key});

  @override
  State<TimestampPage> createState() => _TimestampPageState();
}

class _TimestampPageState extends State<TimestampPage> {
  late final TimestampBloc _bloc;

  @override
  void initState() {
    super.initState();
    _bloc = context.read<TimestampBloc>()..add(const TimestampClockStarted());
  }

  @override
  void dispose() {
    if (!_bloc.isClosed) _bloc.add(const TimestampClockStopped());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TimestampBloc, TimestampState>(
      builder: (context, state) => TimestampView(
        input: state.input,
        zone: state.zone,
        timestamp: state.timestamp,
        error: state.error,
        now: state.now,
        onInputChanged: (input) => _bloc.add(TimestampInputChanged(input)),
        onZoneChanged: (zone) => _bloc.add(TimestampZoneChanged(zone)),
        onNow: () => _bloc.add(const TimestampNowRequested()),
        onDatePicked: (wallTime) => _bloc.add(TimestampDatePicked(wallTime)),
        onClear: () => _bloc.add(const TimestampCleared()),
      ),
    );
  }
}
