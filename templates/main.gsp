<%
    String body = content.body ?: ''

    // Pull the AsciiDoc table of contents out of the body, so the layout can show it in its own column
    def tocMatcher = body =~ /(?s)<div id="toc" class="toc">\s*<div id="toctitle">[^<]*<\/div>\s*(<ul class="sectlevel1">.*?<\/ul>)\s*<\/div>/
    content.fl.toc = null
    if (tocMatcher.find()) {
        content.fl.toc = tocMatcher.group(1)
        body = body.substring(0, tocMatcher.start()) + body.substring(tocMatcher.end())
    }

    // Replace <<LATEST>> with the latest released version, fetched from Maven Central only when needed
    def versionTokens = ['&lt;&lt;LATEST&gt;&gt;', '${flowlogix.examples.bom.version}']
    if (config.latestVersion_group && config.latestVersion_artifact && versionTokens.any { body.contains(it) }) {
        String output = ("https://central.sonatype.com/solrsearch/select?q=g:${config.latestVersion_group}+" +
                "AND+a:${config.latestVersion_artifact}&wt=json&rows=10000").toURL().text
        def versions = new groovy.json.JsonSlurper().parseText(output).response.docs*.v
        String latestVersion = versions.max { a, b ->
            def aParts = a.split(/[-.]/).collect { it.isInteger() ? it as int : it }
            def bParts = b.split(/[-.]/).collect { it.isInteger() ? it as int : it }
            for (int i = 0; i < Math.max(aParts.size(), bParts.size()); i++) {
                def aPart = i < aParts.size() ? aParts[i] : null
                def bPart = i < bParts.size() ? bParts[i] : null
                if (aPart == bPart) continue
                if (aPart == null) return -1
                if (bPart == null) return 1
                int result = (aPart instanceof Integer && bPart instanceof Integer) ? aPart <=> bPart
                        : aPart.toString() <=> bPart.toString()
                if (result != 0) return result
            }
            return 0
        }
        versionTokens.each { body = body.replace(it, latestVersion) }
    }
%>
<article class="doc">
    <header class="doc__header">
<% if (content.fl.section) { %>        <p class="doc__eyebrow">${content.fl.section}</p>
<% } %>        <h1>${content.title}</h1>
<% if (content.description) { %>        <p class="doc__lead">${content.description}</p>
<% } %>    </header>
    <div class="doc__body">
${body}
    </div>
    <footer class="doc__footer">
<% if (config.site_edit_url && content.file) { %>
        <p class="doc__edit"><a href="${config.site_edit_url}${new File(content.file.toString()).name}">Edit this page on GitHub</a></p>
<% } %>
<% if (content.fl.prev || content.fl.next) { %>
        <nav class="pager" aria-label="Previous and next pages">
<%     if (content.fl.prev) { %>            <a class="pager__prev" href="${content.fl.prev.href}"><span>Previous</span>${content.fl.prev.label}</a>
<%     } else { %>            <span></span>
<%     } %>
<%     if (content.fl.next) { %>            <a class="pager__next" href="${content.fl.next.href}"><span>Next</span>${content.fl.next.label}</a>
<%     } %>        </nav>
<% } %>
    </footer>
</article>
