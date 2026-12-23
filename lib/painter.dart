import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'model.dart';
import 'session.dart';
import 'sim.dart';
import 'track.dart';

const Color _grassA = Color(0xFF8CB30B);
const Color _grassB = Color(0xFF83AA07);
const Color _curbCol = Color(0xFFD9A521);
const Color _roadCol = Color(0xFF6D4A3A);
const Color _ink = Color(0xFF111111);

/// World units visible top-to-bottom in the in-race chase camera. Smaller =
/// closer / more zoomed in. Tune this to taste.
const double kCameraViewH = 640;

Path _trackPath(Track t) {
  final path = Path()..moveTo(t.px[0], t.py[0]);
  for (int i = 1; i < t.count; i++) {
    path.lineTo(t.px[i], t.py[i]);
  }
  path.close();
  return path;
}

class _Scuff {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  final double w;
  final Color color;

  const _Scuff(this.x1, this.y1, this.x2, this.y2, this.w, this.color);
}

/// Cached drawing data for one track. The road is split into short chunks so
/// only the parts near the camera are drawn each frame. That keeps memory flat
/// no matter how big the world is (no giant track bitmap).
class _TrackGfx {
  final List<Path> chunks = <Path>[];
  final List<Rect> bounds = <Rect>[];
  final List<_Scuff> scuffs = <_Scuff>[];

  _TrackGfx(Track t) {
    const int per = 16;
    const double pad = kRoadHalf + kCurb + 4;
    final n = t.count;
    for (int s = 0; s < n; s += per) {
      final path = Path()..moveTo(t.px[s], t.py[s]);
      double minX = t.px[s];
      double maxX = minX;
      double minY = t.py[s];
      double maxY = minY;
      final end = math.min(s + per, n);
      for (int i = s + 1; i <= end; i++) {
        final j = i % n;
        final x = t.px[j];
        final y = t.py[j];
        path.lineTo(x, y);
        minX = math.min(minX, x);
        maxX = math.max(maxX, x);
        minY = math.min(minY, y);
        maxY = math.max(maxY, y);
      }
      chunks.add(path);
      bounds.add(Rect.fromLTRB(minX - pad, minY - pad, maxX + pad, maxY + pad));
    }
    final rnd = math.Random(t.def.seed + 99);
    final count = math.max(90, (t.length / 35).round());
    for (int k = 0; k < count; k++) {
      final i = rnd.nextInt(t.count);
      final a = t.ang[i];
      final off = (rnd.nextDouble() * 2 - 1) * (kRoadHalf - 14);
      final cx = t.px[i] - math.sin(a) * off;
      final cy = t.py[i] + math.cos(a) * off;
      final len = 10 + rnd.nextDouble() * 22;
      final w = 3 + rnd.nextDouble() * 3;
      final col = (k % 3 == 0) ? const Color(0x22FFFFFF) : const Color(0x33381F14);
      scuffs.add(_Scuff(cx, cy, cx + math.cos(a) * len, cy + math.sin(a) * len, w, col));
    }
  }
}

final Map<Track, _TrackGfx> _gfxCache = <Track, _TrackGfx>{};

_TrackGfx _gfxFor(Track t) => _gfxCache.putIfAbsent(t, () => _TrackGfx(t));

/// Draws the part of the world inside [view] (grass, road, scuffs, start line
/// and scenery) straight onto the canvas.
void paintWorldView(Canvas canvas, Track t, Rect view, Paint p) {
  final g = _gfxFor(t);
  p.style = PaintingStyle.fill;
  p.color = _grassA;
  canvas.drawRect(view, p);

  const double cell = 90;
  final c0 = (view.left / cell).floor();
  final c1 = (view.right / cell).ceil();
  final r0 = (view.top / cell).floor();
  final r1 = (view.bottom / cell).ceil();
  if ((c1 - c0) * (r1 - r0) <= 700) {
    p.color = _grassB;
    for (int r = r0; r < r1; r++) {
      for (int c = c0; c < c1; c++) {
        if ((r + c) % 2 == 0) {
          canvas.drawRect(Rect.fromLTWH(c * cell, r * cell, cell, cell), p);
        }
      }
    }
  }

  // road: yellow curb band, then dirt on top
  p.style = PaintingStyle.stroke;
  p.strokeCap = StrokeCap.round;
  p.strokeJoin = StrokeJoin.round;
  p.strokeWidth = 2 * (kRoadHalf + kCurb);
  p.color = _curbCol;
  for (int i = 0; i < g.chunks.length; i++) {
    if (g.bounds[i].overlaps(view)) {
      canvas.drawPath(g.chunks[i], p);
    }
  }
  p.strokeWidth = 2 * kRoadHalf;
  p.color = _roadCol;
  for (int i = 0; i < g.chunks.length; i++) {
    if (g.bounds[i].overlaps(view)) {
      canvas.drawPath(g.chunks[i], p);
    }
  }

  // dirt scuffs
  final near = view.inflate(40);
  for (final sc in g.scuffs) {
    if (!near.contains(Offset(sc.x1, sc.y1))) {
      continue;
    }
    p.strokeWidth = sc.w;
    p.color = sc.color;
    canvas.drawLine(Offset(sc.x1, sc.y1), Offset(sc.x2, sc.y2), p);
  }

  // checkered start line
  if (view.inflate(100).contains(Offset(t.px[0], t.py[0]))) {
    p.style = PaintingStyle.fill;
    canvas.save();
    canvas.translate(t.px[0], t.py[0]);
    canvas.rotate(t.ang[0]);
    const double sq = 2 * kRoadHalf / 8;
    for (int row = 0; row < 8; row++) {
      for (int col = 0; col < 2; col++) {
        p.color = ((row + col) % 2 == 0) ? const Color(0xFFFFFFFF) : _ink;
        canvas.drawRect(Rect.fromLTWH(-sq + col * sq, -kRoadHalf + row * sq, sq, sq), p);
      }
    }
    canvas.restore();
  }

  // obstacles
  for (final o in t.obs) {
    final m = o.r + 36;
    if (o.x + m < view.left || o.x - m > view.right || o.y + m < view.top || o.y - m > view.bottom) {
      continue;
    }
    if (o.kind == 0) {
      _tree(canvas, p, o);
    } else if (o.kind == 1) {
      _pond(canvas, p, o);
    } else if (o.kind == 2) {
      _rock(canvas, p, o);
    } else {
      _tire(canvas, p, o);
    }
  }
}

void _tree(Canvas c, Paint p, Obstacle o) {
  final x = o.x;
  final y = o.y;
  final r = o.r;
  p.style = PaintingStyle.fill;
  p.color = const Color(0x33000000);
  c.drawOval(Rect.fromCenter(center: Offset(x + 6, y + 10), width: r * 2.6, height: r * 1.9), p);
  p.color = _ink;
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + r * 0.5, y - 6, r, 14), Radius.circular(5)), p);
  p.color = const Color(0xFF7B5236);
  c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x + r * 0.55, y - 3, r * 0.9, 8), Radius.circular(4)), p);
  final blobs = <List<double>>[
    <double>[0.0, 0.0, 0.78],
    <double>[-0.5, 0.1, 0.55],
    <double>[0.35, -0.42, 0.5],
    <double>[0.1, 0.5, 0.5],
  ];
  p.color = _ink;
  for (final b in blobs) {
    c.drawCircle(Offset(x + b[0] * r, y + b[1] * r), r * b[2] + 4, p);
  }
  p.color = const Color(0xFF32B45A);
  for (final b in blobs) {
    c.drawCircle(Offset(x + b[0] * r, y + b[1] * r), r * b[2], p);
  }
  p.color = const Color(0x3300400F);
  c.drawCircle(Offset(x + r * 0.15, y + r * 0.2), r * 0.35, p);
  p.color = const Color(0x44FFFFFF);
  c.drawCircle(Offset(x - r * 0.25, y - r * 0.25), r * 0.25, p);
}

void _pond(Canvas c, Paint p, Obstacle o) {
  p.style = PaintingStyle.fill;
  p.color = const Color(0x33C5E86A);
  c.drawCircle(Offset(o.x, o.y), o.r + 18, p);
  final blobs = <List<double>>[
    <double>[0.0, 0.0, 0.85],
    <double>[-0.4, 0.4, 0.6],
    <double>[0.35, -0.35, 0.6],
  ];
  p.color = _ink;
  for (final b in blobs) {
    c.drawCircle(Offset(o.x + b[0] * o.r, o.y + b[1] * o.r), o.r * b[2] + 5, p);
  }
  p.color = const Color(0xFF12B5C9);
  for (final b in blobs) {
    c.drawCircle(Offset(o.x + b[0] * o.r, o.y + b[1] * o.r), o.r * b[2], p);
  }
  p.color = const Color(0x55FFFFFF);
  c.drawCircle(Offset(o.x - o.r * 0.25, o.y - o.r * 0.3), o.r * 0.22, p);
}

void _rock(Canvas c, Paint p, Obstacle o) {
  p.style = PaintingStyle.fill;
  p.color = const Color(0x33000000);
  c.drawOval(Rect.fromCenter(center: Offset(o.x + 4, o.y + 7), width: o.r * 2.4, height: o.r * 1.6), p);
  p.color = _ink;
  c.drawCircle(Offset(o.x, o.y), o.r + 4, p);
  c.drawCircle(Offset(o.x + o.r * 0.5, o.y + o.r * 0.2), o.r * 0.7 + 4, p);
  p.color = const Color(0xFF8A939B);
  c.drawCircle(Offset(o.x, o.y), o.r, p);
  c.drawCircle(Offset(o.x + o.r * 0.5, o.y + o.r * 0.2), o.r * 0.7, p);
  p.color = const Color(0x55FFFFFF);
  c.drawCircle(Offset(o.x - o.r * 0.3, o.y - o.r * 0.3), o.r * 0.3, p);
}

void _tire(Canvas c, Paint p, Obstacle o) {
  p.style = PaintingStyle.fill;
  p.color = const Color(0x33000000);
  c.drawCircle(Offset(o.x + 2, o.y + 3), o.r, p);
  p.color = _ink;
  c.drawCircle(Offset(o.x, o.y), o.r, p);
  p.color = const Color(0xFF3E4650);
  c.drawCircle(Offset(o.x, o.y), o.r * 0.62, p);
  p.color = _ink;
  c.drawCircle(Offset(o.x, o.y), o.r * 0.36, p);
}

void drawCar(Canvas canvas, Car c, Paint p) {
  canvas.save();
  canvas.translate(c.x, c.y);
  canvas.rotate(c.a);
  p.style = PaintingStyle.fill;
  p.color = const Color(0x55000000);
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-19, -9, 44, 24), Radius.circular(9)), p);
  p.color = _ink;
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-24, -14, 48, 28), Radius.circular(10)), p);
  p.color = kPalette[c.color % kPalette.length];
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-22, -12, 44, 24), Radius.circular(8)), p);
  p.color = const Color(0xCCFFFFFF);
  canvas.drawRect(Rect.fromLTWH(-20, -2.5, 30, 5), p);
  p.color = const Color(0xFF263238);
  canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(-2, -8, 13, 16), Radius.circular(4)), p);
  p.color = const Color(0xFFFFF176);
  canvas.drawCircle(Offset(20, -7), 2.5, p);
  canvas.drawCircle(Offset(20, 7), 2.5, p);
  canvas.restore();
}

void drawPin(Canvas canvas, double x, double y, Paint p) {
  final tri = Path()
    ..moveTo(x - 9, y - 40)
    ..lineTo(x + 9, y - 40)
    ..lineTo(x, y - 24)
    ..close();
  p.style = PaintingStyle.stroke;
  p.strokeWidth = 5;
  p.strokeJoin = StrokeJoin.round;
  p.color = _ink;
  canvas.drawPath(tri, p);
  p.style = PaintingStyle.fill;
  p.color = const Color(0xFFFFEB3B);
  canvas.drawPath(tri, p);
  p.color = _ink;
  canvas.drawCircle(Offset(x, y - 44), 14, p);
  p.color = const Color(0xFFFFEB3B);
  canvas.drawCircle(Offset(x, y - 44), 10, p);
  p.color = _ink;
  canvas.drawCircle(Offset(x, y - 44), 4, p);
}

const int _kSkidSegs = 90;
const int _kMaxPuffs = 36;

class _Puff {
  final double x;
  final double y;
  final double life;
  final double r;
  double age = 0;

  _Puff(this.x, this.y, this.life, this.r);
}

class _CarFx {
  final Float32List buf = Float32List(_kSkidSegs * 8);
  int head = 0;
  int len = 0;
  bool has = false;
  double lx = 0;
  double ly = 0;
  double rx = 0;
  double ry = 0;
  double smokeT = 0;
  double lastX = 0;
  double lastY = 0;
}

/// Tyre marks and smoke for cars that are sliding. Everything is derived from
/// the car's heading and velocity, so it works for remote cars as well.
class DriftFx {
  final Map<int, _CarFx> _cars = <int, _CarFx>{};
  final List<_Puff> _puffs = <_Puff>[];
  final math.Random _rnd = math.Random();

  void reset() {
    _cars.clear();
    _puffs.clear();
  }

  void update(double dt, List<Car> cars, {bool smoke = true}) {
    for (int i = _puffs.length - 1; i >= 0; i--) {
      final q = _puffs[i];
      q.age += dt;
      if (q.age >= q.life) {
        _puffs.removeAt(i);
      }
    }
    for (final c in cars) {
      final f = _cars.putIfAbsent(c.slot, () => _CarFx());
      final sliding = c.speed > 100 && c.slide.abs() > 48 && c.dist < kRoadHalf + kCurb + 30;
      if (!sliding) {
        f.has = false;
        continue;
      }
      final ca = math.cos(c.a);
      final sa = math.sin(c.a);
      final ax = c.x - ca * 13;
      final ay = c.y - sa * 13;
      final lx = ax - sa * 9.5;
      final ly = ay + ca * 9.5;
      final rx = ax + sa * 9.5;
      final ry = ay - ca * 9.5;
      if (f.has) {
        final dx = lx - f.lx;
        final dy = ly - f.ly;
        if (dx * dx + dy * dy >= 25) {
          final o = f.head * 8;
          f.buf[o] = f.lx;
          f.buf[o + 1] = f.ly;
          f.buf[o + 2] = lx;
          f.buf[o + 3] = ly;
          f.buf[o + 4] = f.rx;
          f.buf[o + 5] = f.ry;
          f.buf[o + 6] = rx;
          f.buf[o + 7] = ry;
          f.head = (f.head + 1) % _kSkidSegs;
          if (f.len < _kSkidSegs) {
            f.len++;
          }
          f.lx = lx;
          f.ly = ly;
          f.rx = rx;
          f.ry = ry;
          f.lastX = lx;
          f.lastY = ly;
        }
      } else {
        f.has = true;
        f.lx = lx;
        f.ly = ly;
        f.rx = rx;
        f.ry = ry;
        f.lastX = lx;
        f.lastY = ly;
      }
      if (smoke) {
        f.smokeT -= dt;
        if (f.smokeT <= 0) {
          f.smokeT = 0.05;
          final left = _rnd.nextBool();
          if (_puffs.length >= _kMaxPuffs) {
            _puffs.removeAt(0);
          }
          _puffs.add(_Puff(left ? lx : rx, left ? ly : ry, 0.5 + _rnd.nextDouble() * 0.35, 7 + _rnd.nextDouble() * 5));
        }
      }
    }
  }

  void paintMarks(Canvas canvas, Paint p, Rect view) {
    p.style = PaintingStyle.stroke;
    p.strokeCap = StrokeCap.round;
    p.strokeWidth = 4.5;
    p.color = const Color(0x4D000000);
    final near = view.inflate(600);
    for (final f in _cars.values) {
      if (f.len == 0 || !near.contains(Offset(f.lastX, f.lastY))) {
        continue;
      }
      final n = f.len * 8;
      final pts = n >= f.buf.length ? f.buf : Float32List.sublistView(f.buf, 0, n);
      canvas.drawRawPoints(ui.PointMode.lines, pts, p);
    }
  }

  void paintSmoke(Canvas canvas, Paint p) {
    p.style = PaintingStyle.fill;
    for (final q in _puffs) {
      final t = q.age / q.life;
      final alpha = ((1 - t) * 110).round();
      p.color = Color.fromARGB(alpha, 236, 236, 232);
      canvas.drawCircle(Offset(q.x, q.y), q.r * (0.6 + 0.9 * t), p);
    }
  }
}

class RacePainter extends CustomPainter {
  final Session s;
  final DriftFx fx;
  final Paint _p = Paint()..isAntiAlias = true;

  RacePainter(this.s, this.fx, Listenable repaint) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    _p.style = PaintingStyle.fill;
    _p.color = _grassA;
    canvas.drawRect(Offset.zero & size, _p);

    final tr = s.track;
    final me = s.myCar;
    canvas.save();
    Rect view;
    if (me != null) {
      // Close chase camera: follow the player's own car and zoom in for an
      // immersive, driver's-eye feel instead of showing the whole track.
      final zoom = size.height / kCameraViewH;
      canvas.translate(size.width / 2, size.height / 2);
      canvas.scale(zoom, zoom);
      canvas.translate(-me.x, -me.y);
      final halfH = kCameraViewH / 2 + 40;
      final halfW = size.width / zoom / 2 + 40;
      view = Rect.fromLTRB(me.x - halfW, me.y - halfH, me.x + halfW, me.y + halfH);
    } else {
      // No car of our own yet (e.g. between races) - fall back to a full
      // fit-the-track view instead of centering on nothing.
      final ww = tr != null ? tr.worldW : kWorldW;
      final wh = tr != null ? tr.worldH : kWorldH;
      final scale = math.min(size.width / ww, size.height / wh);
      canvas.translate((size.width - ww * scale) / 2, (size.height - wh * scale) / 2);
      canvas.scale(scale, scale);
      view = Rect.fromLTWH(0, 0, ww, wh);
    }
    if (tr != null) {
      paintWorldView(canvas, tr, view, _p);
    }
    fx.paintMarks(canvas, _p, view);
    fx.paintSmoke(canvas, _p);
    for (final c in s.cars) {
      if (c != me) {
        drawCar(canvas, c, _p);
      }
    }
    if (me != null) {
      drawCar(canvas, me, _p);
      drawPin(canvas, me.x, me.y, _p);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant RacePainter old) => old.fx != fx || old.s != s;
}

class TrackPreviewPainter extends CustomPainter {
  final Track t;

  TrackPreviewPainter(this.t);

  @override
  void paint(Canvas canvas, Size size) {
    final sc = math.min(size.width / t.worldW, size.height / t.worldH);
    final ox = (size.width - t.worldW * sc) / 2;
    final oy = (size.height - t.worldH * sc) / 2;
    final p = Paint()..isAntiAlias = true;
    p.color = _grassA;
    canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(8)), p);
    canvas.save();
    canvas.translate(ox, oy);
    canvas.scale(sc, sc);
    final path = _trackPath(t);
    p.style = PaintingStyle.stroke;
    p.strokeCap = StrokeCap.round;
    p.strokeJoin = StrokeJoin.round;
    // keep big worlds readable: never thinner than a few screen pixels
    p.strokeWidth = math.max(2 * (kRoadHalf + kCurb), 5.5 / sc);
    p.color = _curbCol;
    canvas.drawPath(path, p);
    p.strokeWidth = math.max(2 * kRoadHalf, 3.5 / sc);
    p.color = _roadCol;
    canvas.drawPath(path, p);
    final mark = math.max(46.0, 4.0 / sc);
    p.style = PaintingStyle.fill;
    p.color = _ink;
    canvas.drawCircle(Offset(t.px[0], t.py[0]), mark, p);
    p.color = const Color(0xFFFFFFFF);
    canvas.drawCircle(Offset(t.px[0], t.py[0]), mark * 0.7, p);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant TrackPreviewPainter old) => old.t != t;
}
