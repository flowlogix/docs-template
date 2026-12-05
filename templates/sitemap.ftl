<?xml version="1.0" encoding="UTF-8"?>
<#-- Sitemap entries must be absolute URLs, so site.canonical.host must be set in jbake.properties, e.g. site.canonical.host=https://docs.flowlogix.com (no trailing slash)
     Each page is listed in its canonical, extension-less form, matching <link rel="canonical"> in header.gsp -->
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
        xsi:schemaLocation="http://www.sitemaps.org/schemas/sitemap/0.9 http://www.sitemaps.org/schemas/sitemap/0.9/sitemap.xsd">
    <#list published_content as content>
        <#assign path = (content.noExtensionUri!content.uri)?remove_ending('.html')?remove_ending('/')/>
        <#if path = 'index'>
            <#assign path = ''/>
        <#elseif path?ends_with('/index')>
            <#assign path = path?remove_ending('index')/>
        </#if>
        <url>
            <loc>${config.site_canonical_host}/${path}</loc>
            <lastmod>${content.date?string("yyyy-MM-dd")}</lastmod>
        </url>
    </#list>
</urlset>
