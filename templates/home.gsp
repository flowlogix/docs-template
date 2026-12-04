<!doctype html>
<html lang="en">
<%include "header.gsp"%>
<body class="home">
<a class="skip-link" href="#content">Skip to content</a>
<%include "menu.gsp"%>
<div class="layout layout--home">
    <aside class="layout__nav">
        <%include "nav.gsp"%>
    </aside>
    <main class="layout__main" id="content">
        <article class="doc doc--home">
            <header class="hero">
                <h1>${content.title}</h1>
<% if (content.description) { %>                <p class="hero__lead">${content.description}</p>
<% } %>            </header>
            <div class="doc__body">
${content.body}
            </div>
        </article>
    </main>
</div>
<%
    // site.moved: "old-anchor|new-page#anchor" pairs, forwarded by site.js
    def moved = (config.site_moved instanceof Collection ? config.site_moved : [config.site_moved]).findAll()
            .collectEntries { String spec -> spec.split(/\|/, 2)*.trim() as List }
    if (moved) {
%><script type="application/json" id="moved-sections">${groovy.json.JsonOutput.toJson(moved)}</script>
<%  } %>
<%include "footer.gsp"%>
</body>
</html>
