(function () {
    'use strict';

    // Syntax highlighting: map AsciiDoc source languages to highlight.js names
    var aliases = { shell: 'bash', sh: 'bash', console: 'bash', xhtml: 'xml', html: 'xml' };
    document.querySelectorAll('pre code[data-lang]').forEach(function (code) {
        var lang = code.getAttribute('data-lang');
        code.classList.add('language-' + (aliases[lang] || lang));
    });
    document.querySelectorAll('pre.highlight > code:not([data-lang])').forEach(function (code) {
        code.classList.add('language-plaintext');
    });
    if (window.hljs) {
        window.hljs.configure({ ignoreUnescapedHTML: true });
        window.hljs.highlightAll();
    }

    // Local preview (jbake -s): the server has no .htaccess rewrites, so link to the .html files directly
    var localPreview = /^(localhost|127\.0\.0\.1|\[::1\])$/.test(location.hostname);

    // Sections that moved to other pages (site.moved in jbake.properties): forward old #anchor links
    var movedData = document.getElementById('moved-sections');
    var hash = decodeURIComponent(location.hash.slice(1));
    if (movedData && hash && !document.getElementById(hash)) {
        var target = JSON.parse(movedData.textContent)[hash];
        if (target) {
            var parts = target.split('#');
            location.replace(parts[0] + (localPreview ? '.html' : '') + (parts[1] ? '#' + parts[1] : ''));
            return;
        }
    }

    if (localPreview) {
        document.querySelectorAll('a[href]').forEach(function (a) {
            var href = a.getAttribute('href');
            var m = /^([A-Za-z0-9_\/.-]*?)([?#].*)?$/.exec(href);
            if (!m || !m[1] || /^[a-z]+:/i.test(href) || /\.[a-z0-9]+$/i.test(m[1]) || /\/$/.test(m[1])) return;
            a.setAttribute('href', m[1] + '.html' + (m[2] || ''));
        });
    }

    // Theme toggle: auto -> light -> dark -> auto. applyTheme() is defined in <head>.
    var themeToggle = document.querySelector('.theme-toggle');
    if (themeToggle && window.applyTheme) {
        var labels = { auto: 'auto (follows your system)', light: 'light', dark: 'dark' };
        var showMode = function (mode) {
            themeToggle.dataset.mode = mode;
            themeToggle.setAttribute('aria-label', 'Theme: ' + labels[mode]);
            themeToggle.title = 'Theme: ' + mode;
        };
        showMode(document.documentElement.dataset.theme || 'auto');
        themeToggle.addEventListener('click', function () {
            var next = { auto: 'light', light: 'dark', dark: 'auto' }[themeToggle.dataset.mode];
            window.applyTheme(next);
            try { if (next === 'auto') localStorage.removeItem('theme'); else localStorage.setItem('theme', next); } catch (e) { /* not saved */ }
            showMode(next);
        });
    }

    // Mobile navigation
    var toggle = document.querySelector('.nav-toggle');
    if (toggle) {
        toggle.addEventListener('click', function () {
            var open = document.body.classList.toggle('nav-open');
            toggle.setAttribute('aria-expanded', String(open));
        });
    }

    // Highlight the current section in "On this page"
    var toc = document.querySelector('.page-toc');
    if (toc && 'IntersectionObserver' in window) {
        var links = {};
        toc.querySelectorAll('a[href^="#"]').forEach(function (a) {
            links[decodeURIComponent(a.getAttribute('href').slice(1))] = a;
        });
        var headings = Array.prototype.filter.call(
            document.querySelectorAll('.doc__body h2[id], .doc__body h3[id]'),
            function (h) { return links[h.id]; });
        var visible = new Set();
        var setActive = function (id) {
            toc.querySelectorAll('a.active').forEach(function (a) { a.classList.remove('active'); });
            if (links[id]) links[id].classList.add('active');
        };
        var observer = new IntersectionObserver(function (entries) {
            entries.forEach(function (e) {
                if (e.isIntersecting) visible.add(e.target.id); else visible.delete(e.target.id);
            });
            var first = headings.find(function (h) { return visible.has(h.id); });
            if (first) setActive(first.id);
        }, { rootMargin: '-72px 0px -65% 0px' });
        headings.forEach(function (h) { observer.observe(h); });
    }
})();
