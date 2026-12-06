// Redirect the bare specifier "three" to our stub (which re-exports the real
// library) so main.js's `new THREE.WebGLRenderer(...)` works headless.
// The stub's own `export * from 'three'` must NOT be redirected (circular).
export async function resolve(specifier, context, next) {
  if (specifier === 'three' && !context.parentURL?.endsWith('three-stub.mjs')) {
    return next('./three-stub.mjs', { ...context, parentURL: import.meta.url });
  }
  return next(specifier, context);
}
