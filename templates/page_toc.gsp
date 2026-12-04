<!doctype html>
<html lang="en">
<%include "header.gsp"%>
<body>
<a class="skip-link" href="#content">Skip to content</a>
<%include "menu.gsp"%>
<div class="layout">
    <aside class="layout__nav">
        <%include "nav.gsp"%>
    </aside>
    <main class="layout__main" id="content">
        <%include "main.gsp"%>
    </main>
    <aside class="layout__toc">
<% if (content.fl.toc) { %>
        <nav class="page-toc" aria-label="On this page">
            <p class="page-toc__title">On this page</p>
            ${content.fl.toc}
        </nav>
<% } %>
    </aside>
</div>
<%include "footer.gsp"%>
</body>
</html>
