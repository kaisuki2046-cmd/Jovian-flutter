{{flutter_js}}
{{flutter_build_config}}

// Host Flutter inside the simulator when present. A normal web tab uses
// Flutter's full-window view. All renderer and fallback assets stay local.
if (location.port === '8108' && location.pathname === '/' &&
    location.hash === '#/synastry' && innerWidth > 520 &&
    !new URLSearchParams(location.search).has('previewPhone')) {
  location.replace('/phone-preview.html' + location.search + location.hash);
} else {
  const config = {hostElement: document.querySelector('[data-flutter-host]')};
  if (location.hostname === '127.0.0.1' || location.hostname === 'localhost') {
    config.fontFallbackBaseUrl = new URL('engine-fonts/', document.baseURI).href;
  }
  _flutter.loader.load({config});
}
