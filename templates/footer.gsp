<footer class="site-footer">
    <div class="site-footer__inner">
        <p>&copy; ${java.time.Year.now()} ${config.site_copyright ?: ''}</p>
        <nav aria-label="Footer">
<% content.fl.footer.each { link -> %>
            <a href="${link.href}">${link.label}</a>
<% } %>
        </nav>
    </div>
</footer>
<%
    if (config.site_scarf_trackingid) {
        out << """<img class="pixel" width="1" height="1" alt="" referrerpolicy="no-referrer-when-downgrade"
                    src="https://static.scarf.sh/a.png?x-pxid=${config.site_scarf_trackingid}" />"""
    }
%>
<script src="https://cdn.jsdelivr.net/gh/highlightjs/cdn-release@11.11.1/build/highlight.min.js"></script>
<script src="${content.fl.root}js/site.js?v=${content.fl.v}"></script>
