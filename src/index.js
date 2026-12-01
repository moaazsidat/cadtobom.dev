// Serves the static site from ./public, plus the installers as plain text so they can be read before running.
export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (url.hostname === "www.cadtobom.dev") {
      url.hostname = "cadtobom.dev";
      return Response.redirect(url.toString(), 301);
    }
    let path = url.pathname;
    if (path === "/install") {
      // A browser gets the page; a shell (curl, wget, PowerShell) gets the script for its platform.
      const ua = request.headers.get("user-agent") || "";
      if (/Mozilla/.test(ua) && !/PowerShell/.test(ua)) return Response.redirect(new URL("/#install", url).toString(), 302);
      path = /PowerShell|Windows/.test(ua) ? "/install.ps1" : "/install.sh";
    }
    if (path === "/install.sh" || path === "/install.ps1") {
      const res = await env.ASSETS.fetch(new URL(path, url));
      return new Response(res.body, {
        status: res.status,
        headers: { "content-type": "text/plain; charset=utf-8", "cache-control": "public, max-age=300" },
      });
    }
    return env.ASSETS.fetch(request);
  },
};
