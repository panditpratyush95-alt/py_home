(() => {
  const downloadLinks = document.querySelectorAll('a[href*="py-windows-release"]');
  downloadLinks.forEach((link) => {
    link.addEventListener('click', () => {
      link.setAttribute('aria-label', 'Download the py Windows release ZIP');
    });
  });
})();
