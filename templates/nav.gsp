<nav class="site-nav" id="site-nav" aria-label="Documentation">
<% content.fl.groups.each { group -> %>
    <div class="site-nav__group">
        <p class="site-nav__title">${group.label}</p>
        <ul>
<%     group.items.each { item -> %>
            <li><a href="${item.href}"<% if (item.active) { %> class="active" aria-current="page"<% } %><% if (item.external) { %> target="_blank" rel="noopener"<% } %>>${item.label}<% if (item.external) { %><span class="ext" aria-hidden="true">&#8599;</span><% } %></a></li>
<%     } %>
        </ul>
    </div>
<% } %>
</nav>
