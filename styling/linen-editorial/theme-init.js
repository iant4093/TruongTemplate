/* Load in <head> before the main bundle to prevent a light/dark flash under strict CSP. */
(function initializeTheme() {
  var storageKey = 'site-theme';
  var theme = 'light';
  try {
    if (window.localStorage.getItem(storageKey) === 'dark') {
      theme = 'dark';
    }
  } catch {
    theme = 'light';
  }
  document.documentElement.dataset.theme = theme;
  document.documentElement.style.colorScheme = theme;
  var themeColor = document.querySelector('meta[name="theme-color"]');
  if (themeColor) {
    themeColor.setAttribute('content', theme === 'dark' ? '#171613' : '#faf8f5');
  }
})();
