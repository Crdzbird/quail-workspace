import { Arena } from './arena.js';
import { layouts, moduleShapes, eyeShapes } from './layouts.js';

const units = 1024;
const maxModules = 177 * 177;
const levels = ['low', 'medium', 'quartile', 'high'];

function rgba(hex, fallback) {
  const h = (hex ?? fallback).replace('#', '');
  const full = h.length === 6 ? `${h}ff` : h;
  return [0, 2, 4, 6].map((i) => parseInt(full.slice(i, i + 2), 16));
}

export class QuailCore {
  constructor(module) {
    this.m = module;
  }

  check(status, step) {
    if (status !== 0) {
      throw new Error(`quail ${step} failed with status ${status}`);
    }
  }

  takeBuffer(slot) {
    const buffer = this.m.HEAP32[slot >> 2];
    const data = this.m._qr_buffer_data(buffer);
    const size = Number(this.m._qr_buffer_size(buffer));
    return { buffer, data, size };
  }

  encode(a, text, ecc) {
    const name = 'qr_encode_options';
    const o = a.struct(name);
    a.set(name, o, 'ecc', Math.max(0, levels.indexOf(ecc ?? 'medium')));
    a.set(name, o, 'min_version', 1);
    a.set(name, o, 'max_version', 40);
    a.set(name, o, 'mask', -1);
    a.set(name, o, 'boost_ecc', 1);
    const bytes = new TextEncoder().encode(text);
    const info = a.struct('qr_encode_info');
    const modules = a.alloc(maxModules);
    this.check(
      this.m._qr_encode(a.bytes(bytes), bytes.length, o, modules, maxModules, info),
      'encode',
    );
    const size = a.get('qr_encode_info', info, 'size');
    return { version: a.get('qr_encode_info', info, 'version'), modules, size };
  }

  geometry(a, code, options) {
    const name = 'qr_geometry_options';
    const o = a.struct(name);
    const shape = Math.max(0, moduleShapes.indexOf(options.shape ?? 'square'));
    const eye = Math.max(0, eyeShapes.indexOf(options.eye ?? 'square'));
    a.set(name, o, 'quiet_zone', options.quietZone ?? 4);
    a.set(name, o, 'timing_as_data', 1);
    a.set(name, o, 'ring_band', 4);
    for (const part of ['data', 'timing']) {
      a.set(name, o, `${part}.shape`, shape);
      a.set(name, o, `${part}.scale`, Math.round((options.scale ?? 1) * units));
      a.set(name, o, `${part}.radius`, Math.round(0.25 * units));
    }
    for (const part of ['finder_frame', 'finder_ball', 'alignment_frame', 'alignment_ball']) {
      a.set(name, o, `${part}.shape`, eye);
      a.set(name, o, `${part}.mirror`, 1);
    }
    const slot = a.alloc(4);
    this.check(
      this.m._qr_geometry_build(code.version, code.modules, code.size * code.size, o, slot),
      'geometry',
    );
    return this.takeBuffer(slot);
  }

  svg(text, options = {}) {
    const a = new Arena(this.m);
    const buffers = [];
    try {
      const ir = this.geometry(a, this.encode(a, text, options.ecc), options);
      buffers.push(ir.buffer);
      const name = 'qr_export_options';
      const o = a.struct(name);
      const ink = rgba(options.color, '#000000');
      const fills = layouts[name].fields.fills;
      for (let i = 0; i < 8; i++) {
        this.m.HEAPU8.set(ink, o + fills + 4 * i);
      }
      this.m.HEAPU8.set(rgba(options.background, '#ffffff'), o + layouts[name].fields.background);
      a.set(name, o, 'width_px', options.size ?? 0);
      a.set(name, o, 'module_points', 4);
      const title = new TextEncoder().encode(options.label ?? text);
      a.set(name, o, 'title', a.bytes(title));
      a.set(name, o, 'title_length', Math.min(title.length, 4096));
      const slot = a.alloc(4);
      this.check(this.m._qr_export_svg(ir.data, BigInt(ir.size), o, slot), 'export');
      const out = this.takeBuffer(slot);
      buffers.push(out.buffer);
      return new TextDecoder().decode(this.m.HEAPU8.slice(out.data, out.data + out.size));
    } finally {
      buffers.forEach((b) => this.m._qr_buffer_free(b));
      a.free();
    }
  }
}
