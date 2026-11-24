/* SPDX-License-Identifier: Apache-2.0 */
/* The quail reader's Web Worker (ADR 0023). It loads its own instance of
   the quail core and runs calls whose structs the page laid out as a
   wasm32 memory image: the image is copied into the heap, its pointer
   fields are relocated by the heap address, and the result buffer or a
   range of the image is posted back. It builds no code at run time and
   encodes no text with the browser's encoder API, so it loads under a
   strict Content Security Policy. */
'use strict';

let core = null;

function call(m) {
  const size = m.image.byteLength;
  const base = core._malloc(size);
  if (base === 0) {
    return { id: m.id, status: 9, bytes: null, region: null };
  }
  core.HEAPU8.set(m.image, base);
  for (const at of m.relocations) {
    core.HEAPU32[(base + at) >> 2] += base;
  }
  const a = m.args.map((offset) => base + offset);
  const status = m.fn === 'read'
    ? core._qr_read(a[0], a[1], a[2])
    : core._qr_measure(a[0], a[1]);
  let bytes = null;
  let region = null;
  if (status === 0 && m.buffer >= 0) {
    const buffer = core.HEAPU32[(base + m.buffer) >> 2];
    const data = core._qr_buffer_data(buffer);
    const length = Number(core._qr_buffer_size(buffer));
    bytes = core.HEAPU8.slice(data, data + length);
    core._qr_buffer_free(buffer);
  }
  if (status === 0 && m.region) {
    const from = base + m.region[0];
    region = core.HEAPU8.slice(from, from + m.region[1]);
  }
  core._free(base);
  return { id: m.id, status, bytes, region };
}

function start(m) {
  try {
    importScripts(m.script);
  } catch (e) {
    self.postMessage({ type: 'error', message: String(e) });
    return;
  }
  createQuailModule({ locateFile: () => m.wasm }).then(
    (created) => {
      core = created;
      self.postMessage({ type: 'ready' });
    },
    (e) => self.postMessage({ type: 'error', message: String(e) }),
  );
}

self.onmessage = (event) => {
  const m = event.data;
  if (m.type === 'init') {
    start(m);
    return;
  }
  const reply = call(m);
  const transfer = [];
  if (reply.bytes) transfer.push(reply.bytes.buffer);
  if (reply.region) transfer.push(reply.region.buffer);
  self.postMessage(reply, transfer);
};
