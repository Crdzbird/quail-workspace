import { QuailCore } from './quail-core.js';

let corePromise;

function loadScript(url) {
  return new Promise((resolve, reject) => {
    const script = document.createElement('script');
    script.src = url;
    script.onload = resolve;
    script.onerror = () => reject(new Error(`Could not load ${url}`));
    document.head.append(script);
  });
}

export function loadQuail({
  scriptUrl = new URL('./quail.js', import.meta.url).href,
  wasmUrl = new URL('./quail.wasm', import.meta.url).href,
} = {}) {
  corePromise ??= (async () => {
    if (typeof globalThis.createQuailModule !== 'function') {
      await loadScript(scriptUrl);
    }
    const module = await globalThis.createQuailModule({ locateFile: () => wasmUrl });
    return new QuailCore(module);
  })();
  return corePromise;
}
