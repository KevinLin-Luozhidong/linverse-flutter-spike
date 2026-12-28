function linverseMath(latex, host) {
  const options = {
    displayMode: true, throwOnError: true, trust: false,
    macros: { '\\unit': '\\mathrm{#1}', '\\vect': '\\vec{#1}' },
  };
  if (!host) return katex.renderToString(latex, options);
  try {
    katex.render(latex, host, options);
    return true;
  } catch {
    host.textContent = latex;
    return false;
  }
}
