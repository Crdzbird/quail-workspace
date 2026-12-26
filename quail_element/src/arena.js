import { layouts } from './layouts.js';

export class Arena {
  constructor(module) {
    this.m = module;
    this.blocks = [];
  }

  alloc(n) {
    const p = this.m._malloc(Math.max(n, 4));
    this.blocks.push(p);
    this.m.HEAPU8.fill(0, p, p + Math.max(n, 4));
    return p;
  }

  struct(name) {
    const p = this.alloc(layouts[name].size);
    this.set(name, p, 'struct_size', layouts[name].size);
    return p;
  }

  set(name, p, field, value, index = 0) {
    this.m.HEAP32[(p + layouts[name].fields[field] + 4 * index) >> 2] = value;
  }

  get(name, p, field) {
    return this.m.HEAP32[(p + layouts[name].fields[field]) >> 2];
  }

  bytes(data) {
    const p = this.alloc(data.length);
    this.m.HEAPU8.set(data, p);
    return p;
  }

  free() {
    this.blocks.forEach((p) => this.m._free(p));
  }
}
