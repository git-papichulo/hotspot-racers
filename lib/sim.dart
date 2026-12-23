import 'dart:math' as math;

import 'model.dart';
import 'track.dart';

const double kMaxSpeed = 290;
const double kAccel = 210;
const double kBrake = 460;
const double kTurnRate = 2.7;
const double kGrip = 12;
const double kOffroad = 0.55;
const double kCarRadius = 16;
const double kStep = 1 / 60.0;

// Steering feel: the wheel follows the stick smoothly, and turns a little
// less at top speed so the car is easier to place on fast sections.
const double kSteerSmooth = 12;

// Drifting: steering hard at speed on the road lets the rear slide. The car
// rotates faster, keeps more speed through the corner, and grip comes back
// as soon as the stick eases off.
const double kDriftOn = 0.72;
const double kDriftOff = 0.52;
const double kDriftMinSpeed = 140;
const double kDriftGrip = 4.4;
const double kDriftTurn = 1.5;
const double kDriftDrag = 0.04;
const double kDriftScrub = 0.05;

// Cornering limits (sideways acceleration, world units / s^2). Tyres hold a
// tight corner only up to a speed; sliding the rear (drift) raises that limit,
// so a drift is the fast way through a sharp turn and a gentle line is the
// fast way through a wide one.
const double kGripLat = 400;
const double kDriftLat = 760;

class Car {
  final int slot;
  String name;
  int color;
  bool isBot;
  int humanId;

  double x = 0;
  double y = 0;
  double a = 0;
  double vx = 0;
  double vy = 0;
  double steer = 0;
  double inSteer = 0;
  bool inBrake = false;

  int idx = 0;
  double dist = 0;
  int crossings = 0;
  double progress = 0;
  bool finished = false;
  double finishTime = 0;
  int place = 1;

  double skill = 1.0;
  double boost = 1.0;
  int level = 1;
  double drift = 0;
  double lane = 0;
  double laneTimer = 0;
  double avoid = 0;
  double stuckT = 0;
  double reverseT = 0;
  final math.Random rnd = math.Random();

  Car(this.slot, this.name, this.color, {this.isBot = false, this.humanId = -1});

  double get speed => math.sqrt(vx * vx + vy * vy);

  /// Sideways speed relative to where the car points (used for drift effects).
  double get slide => -vx * math.sin(a) + vy * math.cos(a);
}

void locateCar(Track t, Car c) {
  final n = t.count;
  int best = c.idx;
  double bd = double.infinity;
  for (int o = -kWindow; o <= kWindow; o++) {
    final i = (c.idx + o + n) % n;
    final dx = c.x - t.px[i];
    final dy = c.y - t.py[i];
    final d = dx * dx + dy * dy;
    if (d < bd) {
      bd = d;
      best = i;
    }
  }
  final prev = c.idx;
  if (prev > n * 3 ~/ 4 && best < n ~/ 4) {
    c.crossings++;
  } else if (prev < n ~/ 4 && best > n * 3 ~/ 4) {
    c.crossings--;
  }
  c.idx = best;
  c.dist = math.sqrt(bd);
  c.progress = c.crossings * t.length + best * t.ds;
}

/// Global nearest-sample search (used once when a car is created).
void snapToTrack(Track t, Car c) {
  int best = 0;
  double bd = double.infinity;
  for (int i = 0; i < t.count; i++) {
    final dx = c.x - t.px[i];
    final dy = c.y - t.py[i];
    final d = dx * dx + dy * dy;
    if (d < bd) {
      bd = d;
      best = i;
    }
  }
  c.idx = best;
  c.dist = math.sqrt(bd);
  c.crossings = 0;
}

void stepCar(Car c, double dt, Track tr, bool go) {
  c.steer += (c.inSteer - c.steer) * math.min(1.0, kSteerSmooth * dt);
  final spd0 = math.sqrt(c.vx * c.vx + c.vy * c.vy);
  double fx = math.cos(c.a);
  double fy = math.sin(c.a);
  double vf = c.vx * fx + c.vy * fy;
  final onRoad = c.dist <= kRoadHalf + 6;

  // drift: hard steering at speed on the road lets the rear slide
  final double th = c.drift > 0.5 ? kDriftOff : kDriftOn;
  final bool want = go && vf > 0 && spd0 >= kDriftMinSpeed && c.steer.abs() >= th && c.dist <= kRoadHalf + kCurb + 20;
  c.drift += ((want ? 1.0 : 0.0) - c.drift) * math.min(1.0, (want ? 7.0 : 6.0) * dt);
  if (c.drift < 0.001) {
    c.drift = 0;
  }

  if (go) {
    final lowSpeed = math.min(1.0, spd0 / 130.0);
    final spdSafe = math.max(spd0, 60.0);
    final rateGrip = math.min(kTurnRate * lowSpeed, kGripLat / spdSafe);
    final rateDrift = math.min(kTurnRate * kDriftTurn * lowSpeed, kDriftLat / spdSafe);
    final rate = rateGrip + (rateDrift - rateGrip) * c.drift;
    c.a += c.steer * rate * (vf >= 0 ? 1.0 : -1.0) * dt;
  }
  fx = math.cos(c.a);
  fy = math.sin(c.a);
  vf = c.vx * fx + c.vy * fy;
  double vl = -c.vx * fy + c.vy * fx;
  final vmax = kMaxSpeed * (onRoad ? 1.0 : kOffroad) * c.skill * c.boost;
  final sp = math.sqrt(vf * vf + vl * vl);
  if (go) {
    if (c.inBrake) {
      vf -= kBrake * dt;
      if (vf < -70) {
        vf = -70;
      }
    } else if (sp < vmax) {
      final lim2 = vmax * vmax - vl * vl;
      final lim = lim2 > 0 ? math.sqrt(lim2) : 0.0;
      vf = math.min(vf + kAccel * dt, lim);
    } else {
      vf -= (sp - vmax) * math.min(1.0, 3.0 * dt);
    }
  } else {
    vf *= math.max(0.0, 1 - 4 * dt);
  }
  final drag = 0.30 + (kDriftDrag - 0.30) * c.drift;
  vf -= vf * c.steer.abs() * drag * dt;
  final grip = kGrip + (kDriftGrip - kGrip) * c.drift;
  vl *= math.exp(-grip * dt);
  if (c.drift > 0.01 && vf > 0) {
    vf = math.max(0.0, vf - vl.abs() * kDriftScrub * c.drift * dt);
  }
  c.vx = fx * vf - fy * vl;
  c.vy = fy * vf + fx * vl;
  c.x += c.vx * dt;
  c.y += c.vy * dt;
  locateCar(tr, c);
  if (c.dist > kBarrier) {
    final i = c.idx;
    final k = kBarrier / c.dist;
    final nx = (c.x - tr.px[i]) / c.dist;
    final ny = (c.y - tr.py[i]) / c.dist;
    c.x = tr.px[i] + (c.x - tr.px[i]) * k;
    c.y = tr.py[i] + (c.y - tr.py[i]) * k;
    final vo = c.vx * nx + c.vy * ny;
    if (vo > 0) {
      c.vx -= nx * vo * 1.4;
      c.vy -= ny * vo * 1.4;
    }
    c.vx *= 0.96;
    c.vy *= 0.96;
    c.dist = kBarrier;
  }
  for (final o in tr.obs) {
    final dx = c.x - o.x;
    final dy = c.y - o.y;
    final rr = o.r + kCarRadius;
    final d2 = dx * dx + dy * dy;
    if (d2 < rr * rr && d2 > 0.0001) {
      final d = math.sqrt(d2);
      final nx = dx / d;
      final ny = dy / d;
      c.x = o.x + nx * rr;
      c.y = o.y + ny * rr;
      final vn = c.vx * nx + c.vy * ny;
      if (vn < 0) {
        c.vx -= nx * vn * 1.5;
        c.vy -= ny * vn * 1.5;
      }
      c.vx *= 0.85;
      c.vy *= 0.85;
    }
  }
}

/// Dispatches to the bot driver for the car's skill level and adds a simple
/// "back out when stuck" recovery.
void botControl(Car c, Track tr, double dt, List<Car> cars) {
  final spd = c.speed;
  if (spd < 20) {
    c.stuckT += dt;
  } else {
    c.stuckT = math.max(0.0, c.stuckT - 2 * dt);
  }
  if (c.stuckT > 1.3) {
    c.stuckT = 0;
    c.reverseT = 0.9;
  }
  if (c.level >= 3) {
    expertControl(c, tr, dt, cars);
  } else {
    _classicControl(c, tr, dt);
  }
  if (c.reverseT > 0) {
    c.reverseT -= dt;
    c.inBrake = true;
    c.inSteer = -c.inSteer;
  }
}

void _classicControl(Car c, Track tr, double dt) {
  final n = tr.count;
  final spd = c.speed;
  c.laneTimer -= dt;
  if (c.laneTimer <= 0) {
    c.laneTimer = 1.0 + c.rnd.nextDouble() * 2.0;
    c.lane = (c.rnd.nextDouble() * 2 - 1) * 30;
  }
  final look = 4 + (spd / 55).floor();
  final ti = (c.idx + look) % n;
  final nx = -math.sin(tr.ang[ti]);
  final ny = math.cos(tr.ang[ti]);
  final tx = tr.px[ti] + nx * c.lane;
  final ty = tr.py[ti] + ny * c.lane;
  final desired = math.atan2(ty - c.y, tx - c.x);
  final diff = wrapPi(desired - c.a);
  c.inSteer = (diff * 2.4).clamp(-1.0, 1.0).toDouble();
  final vs = tr.safe[c.idx] * c.skill;
  c.inBrake = spd > vs * 1.08;
}

/// Expert driver: follows the racing line, brakes to the planned speed
/// profile, drifts through the tight corners and goes around slower cars.
void expertControl(Car c, Track tr, double dt, List<Car> cars) {
  final n = tr.count;
  final spd = c.speed;
  final idx = c.idx;
  final look = 62 + spd * 0.19;
  final li = (idx + (look / tr.ds).round()) % n;
  final fx = math.cos(c.a);
  final fy = math.sin(c.a);
  double push = 0;
  for (final o in cars) {
    if (identical(o, c) || o.finished) {
      continue;
    }
    final dx = o.x - c.x;
    final dy = o.y - c.y;
    final ahead = dx * fx + dy * fy;
    if (ahead < 6 || ahead > 100) {
      continue;
    }
    final lat = -dx * fy + dy * fx;
    if (lat.abs() > 36) {
      continue;
    }
    push += (lat >= 0 ? -1.0 : 1.0) * (1.0 - ahead / 100.0);
  }
  final want = (push * 46).clamp(-46.0, 46.0).toDouble();
  c.avoid += (want - c.avoid) * math.min(1.0, 5.0 * dt);
  final off = (tr.loff[li] + c.avoid).clamp(-(kRoadHalf - 18), kRoadHalf - 18).toDouble();
  final nx = -math.sin(tr.ang[li]);
  final ny = math.cos(tr.ang[li]);
  final tx = tr.px[li] + nx * off;
  final ty = tr.py[li] + ny * off;
  final desired = math.atan2(ty - c.y, tx - c.x);
  final diff = wrapPi(desired - c.a);
  c.inSteer = (diff * 2.6).clamp(-1.0, 1.0).toDouble();
  final lead = (spd * 0.10 / tr.ds).round() + 1;
  final vt = tr.lvel[(idx + lead) % n] * c.skill * c.boost;
  c.inBrake = spd > vt * 1.03;
}

void placeOnGrid(Track t, List<Car> cars, math.Random rnd) {
  final order = List<int>.generate(cars.length, (int i) => i);
  order.shuffle(rnd);
  final n = t.count;
  for (int k = 0; k < cars.length; k++) {
    final c = cars[order[k]];
    final row = k ~/ 2;
    final col = k % 2;
    final idx = (n - ((40 + row * 55) / t.ds).round()) % n;
    final a = t.ang[idx];
    final off = col == 0 ? -26.0 : 26.0;
    c.x = t.px[idx] - math.sin(a) * off;
    c.y = t.py[idx] + math.cos(a) * off;
    c.a = a;
    c.vx = 0;
    c.vy = 0;
    c.steer = 0;
    c.idx = idx;
    c.crossings = 0;
    c.finished = false;
    locateCar(t, c);
  }
}

class RaceSim {
  final Track track;
  final int laps;
  final List<Car> cars;

  RacePhase phase = RacePhase.countdown;
  double clock = -3.5;
  double _acc = 0;
  double _firstFinish = -1;

  RaceSim(this.track, this.laps, this.cars);

  void update(double frameDt) {
    _acc += frameDt;
    if (_acc > 0.25) {
      _acc = 0.25;
    }
    while (_acc >= kStep) {
      _acc -= kStep;
      _tick(kStep);
    }
  }

  void _tick(double dt) {
    if (phase == RacePhase.countdown) {
      clock += dt;
      if (clock >= 0) {
        phase = RacePhase.racing;
      }
    } else if (phase == RacePhase.racing) {
      clock += dt;
    }
    final go = phase == RacePhase.racing;
    double lead = -1;
    for (final c in cars) {
      if (!c.isBot && c.progress > lead) {
        lead = c.progress;
      }
    }
    for (final c in cars) {
      if (c.isBot && c.level >= 3 && lead >= 0) {
        c.boost = 1.0 + 0.025 * ((lead - c.progress - 120) / 500).clamp(0.0, 1.0);
      } else {
        c.boost = 1.0;
      }
      if (go && (c.isBot || c.finished)) {
        botControl(c, track, dt, cars);
      }
      stepCar(c, dt, track, go);
      if (go && !c.finished && c.crossings > laps) {
        c.finished = true;
        c.finishTime = clock;
        if (_firstFinish < 0) {
          _firstFinish = clock;
        }
      }
    }
    _collide();
    _rank();
    if (phase == RacePhase.racing) {
      bool humansLeft = false;
      for (final c in cars) {
        if (!c.isBot && !c.finished) {
          humansLeft = true;
        }
      }
      final timeout = _firstFinish >= 0 && clock - _firstFinish > 30;
      if (!humansLeft || timeout) {
        phase = RacePhase.finished;
      }
    }
  }

  void _collide() {
    const double r2 = kCarRadius * 2;
    for (int i = 0; i < cars.length; i++) {
      final a = cars[i];
      if (a.finished) {
        continue;
      }
      for (int j = i + 1; j < cars.length; j++) {
        final b = cars[j];
        if (b.finished) {
          continue;
        }
        final dx = b.x - a.x;
        final dy = b.y - a.y;
        final d2 = dx * dx + dy * dy;
        if (d2 >= r2 * r2 || d2 < 0.0001) {
          continue;
        }
        final d = math.sqrt(d2);
        final nx = dx / d;
        final ny = dy / d;
        final overlap = r2 - d;
        a.x -= nx * overlap * 0.5;
        a.y -= ny * overlap * 0.5;
        b.x += nx * overlap * 0.5;
        b.y += ny * overlap * 0.5;
        final rv = (b.vx - a.vx) * nx + (b.vy - a.vy) * ny;
        if (rv < 0) {
          final imp = -rv * 0.6;
          a.vx -= nx * imp;
          a.vy -= ny * imp;
          b.vx += nx * imp;
          b.vy += ny * imp;
        }
      }
    }
  }

  void _rank() {
    final order = List<Car>.from(cars);
    order.sort((Car a, Car b) {
      if (a.finished && b.finished) {
        return a.finishTime.compareTo(b.finishTime);
      }
      if (a.finished) {
        return -1;
      }
      if (b.finished) {
        return 1;
      }
      return b.progress.compareTo(a.progress);
    });
    for (int i = 0; i < order.length; i++) {
      order[i].place = i + 1;
    }
  }
}
