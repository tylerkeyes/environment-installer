  /**
   * Cloudflare Worker: serves editor install script as raw text.
   */
  const SCRIPT_RAW_URL =
    "https://raw.githubusercontent.com/tylerkeyes/environment-installer/main/install.sh";

  export default {
    async fetch() {
      const upstream = await fetch(SCRIPT_RAW_URL, {
        cf: { cacheEverything: false },
        headers: { "User-Agent": "editor-installer-worker" },
      });

      if (!upstream.ok) {
        return new Response(
          `Failed to fetch install script (${upstream.status} ${upstream.statusText})\n`,
          {
            status: 502,
            headers: {
              "Content-Type": "text/plain; charset=utf-8",
              "Cache-Control": "no-store",
            },
          }
        );
      }

      return new Response(await upstream.text(), {
        headers: {
          "Content-Type": "text/plain; charset=utf-8",
          "Cache-Control": "no-store",
          "X-Content-Type-Options": "nosniff",
        },
      });
    },
  };
