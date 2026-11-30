import 'dart:math';

import '../../image_generator/data/psychedelic_recipe.dart';

/// How a psychedelic picture moves in a video, drawn from the same seed as
/// the picture itself.
///
/// The picture turns around its swirl center, the spiral breathes, the
/// center drifts along a figure eight, the shapes melt and flow, the rings
/// spread out and the colors cycle. Every movement goes round a whole number
/// of times per loop, so the last frame leads smoothly back into the first
/// and the video can play on repeat without a jump.
class PsychedelicMotion {
  const PsychedelicMotion._({
    required this.spin,
    required this.breathPhase,
    required this.driftPhases,
    required this.warpSpeeds,
    required this.waveSpeeds,
    required this.ringSpeed,
    required this.colorCycles,
  });

  /// Draws every choice from a generator seeded with [seed] (mixed, so the
  /// movement is not tied to the picture's own choices).
  factory PsychedelicMotion.fromSeed(int seed) {
    final random = Random(seed ^ 0x6D6F7665);
    int speed() => (1 + random.nextInt(2)) * (random.nextBool() ? 1 : -1);
    double angle() => random.nextDouble() * 2 * pi;

    return PsychedelicMotion._(
      spin: random.nextBool() ? 1 : -1,
      breathPhase: angle(),
      driftPhases: [angle(), angle()],
      warpSpeeds: [for (var i = 0; i < 4; i++) speed()],
      waveSpeeds: [for (var i = 0; i < 3; i++) speed()],
      ringSpeed: 2 + random.nextInt(2),
      colorCycles: random.nextBool() ? 1 : -1,
    );
  }

  /// Seconds one loop of the movement lasts, roughly: long videos go round
  /// more times instead of slowing down.
  static const loopSeconds = 5;

  /// Which way the picture turns: a whole turn per loop.
  final int spin;

  final double breathPhase;
  final List<double> driftPhases;

  /// Turns per loop of the phase of each domain-warp wave and plane wave.
  final List<int> warpSpeeds;
  final List<int> waveSpeeds;

  /// Rings that spread out from the center per loop.
  final int ringSpeed;

  /// Times the colors go around the palette per loop, and which way.
  final int colorCycles;

  /// How many loops a video of [seconds] goes round.
  static int loopsFor(int seconds) => max(1, (seconds / loopSeconds).round());

  /// The frame at [progress] — 0 at the start, 1 at the end, which is the
  /// start again — of a video that goes round [loops] times.
  PsychedelicFrame at(double progress, {int loops = 1}) {
    final angle = 2 * pi * progress * loops;
    return PsychedelicFrame(
      turn: spin * angle,
      swirl: 1 + 0.4 * sin(angle + breathPhase),
      centerX: 0.15 * sin(angle + driftPhases[0]),
      centerY: 0.15 * sin(2 * angle + driftPhases[1]),
      warpPhases: [for (final speed in warpSpeeds) speed * angle],
      wavePhases: [for (final speed in waveSpeeds) speed * angle],
      ringPhase: -ringSpeed * angle,
      colorShift: colorCycles * progress * loops,
    );
  }
}
