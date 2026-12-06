// Re-exports real three but replaces WebGLRenderer with a headless stub so
// the REAL src/main.js can boot under Node for integration testing.
export * from 'three';
export class WebGLRenderer {
  constructor() {
    this.domElement = globalThis.document.createElement('canvas');
    this.shadowMap = { enabled: false, type: 0 };
    this.outputColorSpace = '';
    this.toneMapping = 0;
  }
  setSize() {} setPixelRatio() {} render() {} setClearColor() {} dispose() {}
  getPixelRatio() { return 1; }
}
