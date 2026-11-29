const articles = [...document.querySelectorAll('main article')];
const languageLinks = document.querySelectorAll('[data-language]');

function showLanguage() {
  const requested = new URLSearchParams(location.search).get('lang');
  const hash = location.hash.slice(1);
  const active = articles.find(article => article.id === requested)
    ?? articles.find(article => article.id === hash)
    ?? articles.find(article => article.id === 'en');

  for (const article of articles) {
    article.hidden = article !== active;
  }

  for (const link of languageLinks) {
    if (link.dataset.language === active.id) {
      link.setAttribute('aria-current', 'true');
    } else {
      link.removeAttribute('aria-current');
    }
  }

  document.documentElement.lang = active.lang;
  document.title = active.querySelector('h1').textContent + ' · TolongLah';
}

for (const link of languageLinks) {
  link.addEventListener('click', event => {
    if (event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;

    event.preventDefault();
    history.pushState(null, '', '?lang=' + link.dataset.language);
    showLanguage();
  });
}

for (const email of document.querySelectorAll('[data-email]')) {
  const address = email.textContent.trim();
  if (!/^[^\s<>@]+@[^\s<>@]+\.[^\s<>@]+$/.test(address)) continue;

  const link = document.createElement('a');
  link.href = 'mailto:' + encodeURIComponent(address).replace('%40', '@');
  link.textContent = address;
  email.replaceChildren(link);
}

window.addEventListener('popstate', showLanguage);
showLanguage();
