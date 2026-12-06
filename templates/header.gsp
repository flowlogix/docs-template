<%
    // Shared model for all includes: site navigation, current page and its neighbours
    def asList = { v -> v == null ? [] : (v instanceof Collection ? v as List : [v]) }
    def pageName = (content.uri ?: '').replaceAll(/\.html$/, '')
    def root = content.rootpath ?: ''
    def hrefOf = { String target ->
        if (target ==~ /^https?:.*/) return target
        if (target == 'index') return root ?: './'
        return root + target
    }
    def groups = asList(config.site_nav).collect { g ->
        [label: config["site_nav_${g}_label"],
         items: asList(config["site_nav_${g}_items"]).collect { String spec ->
             def parts = spec.split(/\|/, 2)*.trim()
             [page: parts[0], label: parts[1], href: hrefOf(parts[0]),
              external: parts[0] ==~ /^https?:.*/, active: parts[0] == pageName]
         }]
    }
    def pages = groups*.items.flatten().findAll { !it.external }
    def idx = pages.findIndexOf { it.active }
    content.fl = [
        root    : root,
        v       : Long.toString(System.currentTimeMillis().intdiv(1000), 36),
        page    : pageName,
        groups  : groups,
        prev    : idx > 0 ? pages[idx - 1] : null,
        next    : idx >= 0 && idx < pages.size() - 1 ? pages[idx + 1] : null,
        section : groups.find { g -> g.items.any { it.active } }?.label,
        links   : asList(config.site_links).collect { [label: config["site_links_${it}_label"], href: config["site_links_${it}_url"]] },
        footer  : asList(config.site_footer).collect { [label: config["site_footer_${it}_label"], href: hrefOf(config["site_footer_${it}_url"])] },
    ]
    def pageTitle = (content.title && content.title != config.site_title) ? "${content.title} | ${config.site_title}" : config.site_title
    // Absolute, extension-less URL, same as in sitemap.ftl; site.canonical.host has no trailing slash
    // Production host, not site.host, so local jbake serving is unaffected; fail the build if it is missing
    if (!config.site_canonical_host) {
        throw new IllegalStateException('Set site.canonical.host in jbake.properties, e.g. site.canonical.host=https://docs.flowlogix.com')
    }
    def canonicalUrl = "${config.site_canonical_host}/${pageName.replaceAll(/(^|\/)index$/, '$1')}"
%><head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <meta name="generator" content="jbake">
  <meta name="robots" content="index, follow">
  <meta name="description" content="${content.description ?: config.site_description}">
  <% if (content.keywords) { %><meta name="keywords" content="${content.keywords}"><% } %>
  <title>${pageTitle}</title>
  <link rel="canonical" href="${canonicalUrl}">

  <meta property="og:type" content="${pageName == 'index' ? 'website' : 'article'}">
  <meta property="og:site_name" content="${config.site_title}">
  <meta property="og:title" content="${content.title ?: config.site_title}">
  <meta property="og:description" content="${content.description ?: config.site_description}">
  <meta property="og:url" content="${canonicalUrl}">
  <meta property="og:image" content="${config.site_canonical_host}/android-icon-192x192.png">
  <meta name="twitter:card" content="summary">

  <link rel="stylesheet" href="${root}css/site.css?v=${content.fl.v}">
  <link rel="stylesheet" data-scheme="light" media="(prefers-color-scheme: light)" href="https://cdn.jsdelivr.net/gh/highlightjs/cdn-release@11.11.1/build/styles/github.min.css">
  <link rel="stylesheet" data-scheme="dark" media="(prefers-color-scheme: dark)" href="https://cdn.jsdelivr.net/gh/highlightjs/cdn-release@11.11.1/build/styles/github-dark.min.css">

  <link rel="icon" href="${root}favicon.ico">
  <link rel="icon" type="image/png" sizes="32x32" href="${root}favicon-32x32.png">
  <link rel="icon" type="image/png" sizes="16x16" href="${root}favicon-16x16.png">
  <link rel="apple-touch-icon" sizes="180x180" href="${root}apple-icon-180x180.png">
  <link rel="manifest" href="${root}manifest.json">
  <meta name="theme-color" data-scheme="light" content="#ffffff" media="(prefers-color-scheme: light)">
  <meta name="theme-color" data-scheme="dark" content="#0f1419" media="(prefers-color-scheme: dark)">
  <script>
    // Theme: "light", "dark", or auto (no data-theme, follow the OS). Applied before paint to avoid a flash.
    // site.js owns the toggle; this only restores the saved choice.
    window.applyTheme = function (theme) {
      var root = document.documentElement;
      if (theme === 'light' || theme === 'dark') root.dataset.theme = theme; else delete root.dataset.theme;
      document.querySelectorAll('[data-scheme]').forEach(function (el) {
        var scheme = el.dataset.scheme;
        el.media = !root.dataset.theme ? '(prefers-color-scheme: ' + scheme + ')' : (scheme === theme ? 'all' : 'not all');
      });
    };
    try { applyTheme(localStorage.getItem('theme')); } catch (e) { /* storage unavailable: stay on auto */ }
  </script>
<%
    // schema.org Person markup on the page named by site.person.page (an "About" page), built from site.person.* in jbake.properties
    if (config.site_person_page && pageName == config.site_person_page) {
        def personId = "${canonicalUrl}#person"
        def org = config.site_person_org_name ? ([
            '@type': 'Organization', name: config.site_person_org_name, url: config.site_person_org_url,
            sameAs : asList(config.site_person_org_sameAs),
        ] + (config.site_person_org_founder == 'true' ? [founder: ['@id': personId]] : [:])).findAll { k, v -> v } : null
        def member = config.site_person_memberOf_name ? [
            '@type': 'Organization', name: config.site_person_memberOf_name, url: config.site_person_memberOf_url] : null
        def person = [
            '@type'      : 'Person', '@id': personId, url: canonicalUrl,
            name         : config.site_person_name, alternateName: config.site_person_alternateName,
            jobTitle     : config.site_person_jobTitle, description: config.site_person_description,
            worksFor     : org, memberOf: member,
            knowsAbout   : asList(config.site_person_knowsAbout), sameAs: asList(config.site_person_sameAs),
        ].findAll { k, v -> v }
        def ld = ['@context': 'https://schema.org', '@type': 'ProfilePage', url: canonicalUrl, mainEntity: person]
        // "</" is escaped so a value can't close the script element
%>  <script type="application/ld+json">${groovy.json.JsonOutput.toJson(ld).replace('</', '<\\/')}</script>
<% } %></head>
