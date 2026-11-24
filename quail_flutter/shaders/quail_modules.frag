/* SPDX-License-Identifier: Apache-2.0 */
/*
 * Module field of quail (ADR 0016): the coverage of one code's modules at
 * a point of a transition. Mirrored in lib/src/motion/effect_model.dart.
 */
#version 460 core

#include <flutter/runtime_effect.glsl>

precision highp float;

/// x, y: symbol origin in units; z: modules per side; w: units per pixel.
uniform vec4 uGrid;
/// x: progress; y: spread; z: floor; w: 1 to enter, -1 to leave.
uniform vec4 uTiming;
/// x: order; y: look; z: easing; w: 0 for mask mode, 1 for shape mode.
uniform vec4 uMode;
/// xy: radial focus (0 to 1); zw: linear direction.
uniform vec4 uFocus;
/// x: kind (0 box, 1 circle, 2 diamond); y: half size; z: radius;
/// w: 1 when the shape fills its cell and must bleed into neighbours.
uniform vec4 uShapeA;
uniform vec4 uShapeB;
/// 1 to morph from shape A to shape B with each module's progress.
uniform float uMorph;
/// One texel per module; red 0 absent, 0.5 pinned, 1 animated.
uniform sampler2D uState;

out vec4 fragColor;

const float kUnit = 1024.0;

float farthestCorner(vec2 f) {
  return max(max(length(f), length(f - vec2(1.0, 0.0))),
             max(length(f - vec2(0.0, 1.0)), length(f - vec2(1.0, 1.0))));
}

float delayOf(vec2 cell, float n) {
  vec2 c = (cell + 0.5) / n;
  float order = uMode.x;
  float delay = 0.0;
  if (order < 0.5) {
    delay = 0.0;
  } else if (order < 1.5) {
    delay = (cell.y * n + cell.x) / max(n * n - 1.0, 1.0);
  } else if (order < 2.5) {
    float far = max(farthestCorner(uFocus.xy), 0.0001);
    delay = clamp(length(c - uFocus.xy) / far, 0.0, 1.0);
  } else if (order < 3.5) {
    vec2 d = uFocus.zw;
    float lo = min(min(0.0, d.x), min(d.y, d.x + d.y));
    float hi = max(max(0.0, d.x), max(d.y, d.x + d.y));
    delay = clamp((dot(c, d) - lo) / max(hi - lo, 0.0001), 0.0, 1.0);
  } else {
    delay = fract(sin(cell.x * 12.9898 + cell.y * 78.233) * 43758.5453);
  }
  return delay;
}

float ease(float p) {
  float eased = p;
  if (uMode.z < 0.5) {
    eased = p;
  } else if (uMode.z < 1.5) {
    eased = p * p * (3.0 - 2.0 * p);
  } else {
    float q = 1.0 - p;
    eased = 1.0 - q * q * q;
  }
  return eased;
}

float shapeDistance(vec2 q, vec4 s, float pixel) {
  float h = s.y + s.w * pixel;
  float dist = 0.0;
  if (s.x < 0.5) {
    vec2 a = abs(q) - vec2(h - s.z);
    dist = length(max(a, 0.0)) + min(max(a.x, a.y), 0.0) - s.z;
  } else if (s.x < 1.5) {
    dist = length(q) - h;
  } else {
    dist = (abs(q.x) + abs(q.y) - h) * 0.70710678;
  }
  return dist;
}

/// Every path ends at the one write of fragColor and the texture is sampled
/// outside any branch (flutter/flutter#190809: texture samplers next to
/// several returns may not compile on Windows).
void main() {
  vec2 p = FlutterFragCoord().xy - uGrid.xy;
  float n = uGrid.z;
  vec2 cell = floor(p / kUnit);
  bool near = cell.x >= -1.0 && cell.y >= -1.0 && cell.x <= n && cell.y <= n;
  cell = clamp(cell, vec2(0.0), vec2(n - 1.0));
  float state = texture(uState, (cell + 0.5) / n).r;
  float cover = 0.0;
  if (near && state >= 0.25) {
    float spread = max(uTiming.y, 0.0001);
    float delay = delayOf(cell, n);
    float progress = ease(clamp((uTiming.x - delay * (1.0 - spread)) / spread,
                                0.0, 1.0));
    float shown = uTiming.w > 0.0 ? progress : 1.0 - progress;
    if (state < 0.75) {
      shown = 1.0;
    }
    float v = mix(uTiming.z, 1.0, shown);
    float alpha = uMode.y > 0.5 && uMode.y < 1.5 ? 1.0 : v;
    float scale = uMode.y < 0.5 ? 1.0 : v;
    if (scale >= 0.001) {
      float pixel = uGrid.w;
      vec2 q = (p - (cell + 0.5) * kUnit) / scale;
      float dist = 0.0;
      if (uMode.w < 0.5) {
        dist = shapeDistance(q, vec4(0.0, kUnit * 0.5, 0.0, 1.0), pixel);
      } else {
        float a = shapeDistance(q, uShapeA, pixel);
        float b = shapeDistance(q, uShapeB, pixel);
        dist = mix(a, b, uMorph * progress);
      }
      cover = clamp(0.5 - dist * scale / pixel, 0.0, 1.0) * alpha;
    }
  }
  fragColor = vec4(cover);
}
