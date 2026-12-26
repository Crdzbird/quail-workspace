import { loadQuail } from './load.js';

export { loadQuail } from './load.js';
export { QuailCore } from './quail-core.js';

export class QuailCodeElement extends HTMLElement {
  static observedAttributes = ['data', 'ecc', 'shape', 'scale', 'eye', 'color', 'background', 'size', 'label'];

  constructor() {
    super();
    this.attachShadow({ mode: 'open' });
  }

  connectedCallback() {
    this.render();
  }

  attributeChangedCallback() {
    this.render();
  }

  async render() {
    const data = this.getAttribute('data');
    if (!this.isConnected || !data) {
      return;
    }
    try {
      const core = await loadQuail();
      const scale = this.getAttribute('scale');
      this.shadowRoot.innerHTML = core.svg(data, {
        ecc: this.getAttribute('ecc') ?? undefined,
        shape: this.getAttribute('shape') ?? undefined,
        eye: this.getAttribute('eye') ?? undefined,
        scale: scale === null ? undefined : Number(scale),
        color: this.getAttribute('color') ?? undefined,
        background: this.getAttribute('background') ?? undefined,
        size: Number(this.getAttribute('size') ?? 0),
        label: this.getAttribute('label') ?? undefined,
      });
      this.dispatchEvent(new CustomEvent('quail-render'));
    } catch (error) {
      this.shadowRoot.innerHTML = '';
      this.dispatchEvent(new CustomEvent('quail-error', { detail: error }));
    }
  }
}

if (!customElements.get('quail-code')) {
  customElements.define('quail-code', QuailCodeElement);
}
