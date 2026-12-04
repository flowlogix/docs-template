<header class="site-header">
    <div class="site-header__inner">
        <button class="nav-toggle" type="button" aria-controls="site-nav" aria-expanded="false" aria-label="Open navigation">
            <svg width="20" height="20" viewBox="0 0 20 20" aria-hidden="true"><path d="M3 5h14M3 10h14M3 15h14" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>
        </button>
        <a class="brand" href="${content.fl.root ?: './'}">
            <span>${config.site_title.endsWith(' Docs') ? config.site_title - ' Docs' : config.site_title}</span><% if (config.site_title.endsWith(' Docs')) { %><span class="brand__suffix">Docs</span><% } %>
        </a>
        <nav class="site-header__links" aria-label="External links">
<% content.fl.links.each { link -> %>
            <a href="${link.href}">${link.label}</a>
<% } %>
        </nav>
        <button class="theme-toggle" type="button" data-mode="auto" aria-label="Theme: auto (follows your system)" title="Theme: auto">
            <svg class="theme-toggle__auto" width="18" height="18" viewBox="0 0 20 20" aria-hidden="true"><circle cx="10" cy="10" r="7" fill="none" stroke="currentColor" stroke-width="1.6"/><path d="M10 3a7 7 0 0 1 0 14z" fill="currentColor"/></svg>
            <svg class="theme-toggle__light" width="18" height="18" viewBox="0 0 20 20" aria-hidden="true"><circle cx="10" cy="10" r="3.5" fill="none" stroke="currentColor" stroke-width="1.6"/><path d="M10 1.5v2.5M10 16v2.5M1.5 10H4M16 10h2.5M4 4l1.8 1.8M14.2 14.2L16 16M4 16l1.8-1.8M14.2 5.8L16 4" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/></svg>
            <svg class="theme-toggle__dark" width="18" height="18" viewBox="0 0 20 20" aria-hidden="true"><path d="M16.5 12.5A7 7 0 0 1 7.5 3.5a7 7 0 1 0 9 9z" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/></svg>
        </button>
    </div>
</header>
