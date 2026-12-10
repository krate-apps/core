# Tunarr Vite/router is /web. Keep streams untouched. Only rewrite quoted
# "/web" in HTML/JS so the SPA stays under {{BASE}}/web (no rematch).
@app_route_{{ROUTE_TAG}}_slash {
	path {{BASE}} {{BASE_SLASH}}
}
redir @app_route_{{ROUTE_TAG}}_slash {{BASE_SLASH}}web 302

@app_route_{{ROUTE_TAG}}_ui {
	path {{BASE}}/web {{BASE}}/web/ {{BASE}}/web/*
}
route @app_route_{{ROUTE_TAG}}_ui {
	authorize with torrent_apps_policy
	uri strip_prefix {{BASE}}
	replace "\"/web/\"" "\"{{BASE}}/web/\""
	replace "\"/web/" "\"{{BASE}}/web/"
	replace "\"/web\"" "\"{{BASE}}/web\""
	replace "'/web/'" "'{{BASE}}/web/'"
	replace "'/web/" "'{{BASE}}/web/"
	replace "'/web'" "'{{BASE}}/web'"
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up X-Forwarded-Prefix {{BASE}}
		header_up Accept-Encoding identity
		header_down -Content-Length
		header_down -x-webkit-csp
		header_down -content-security-policy
		header_down Location ^/(.*)$ "{{BASE_SLASH}}$1"
		header_down +Set-Cookie "krate_tn={{USERNAME}}; Path=/; SameSite=Lax"
	}
}

@app_route_{{ROUTE_TAG}} {
	path {{BASE}} {{BASE_SLASH}} {{BASE_SLASH}}*
}
route @app_route_{{ROUTE_TAG}} {
	authorize with torrent_apps_policy
	uri strip_prefix {{BASE}}
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up X-Forwarded-Prefix {{BASE}}
		header_up -Accept-Encoding
		header_down -x-webkit-csp
		header_down -content-security-policy
		header_down Location ^/(.*)$ "{{BASE_SLASH}}$1"
		header_down +Set-Cookie "krate_tn={{USERNAME}}; Path=/; SameSite=Lax"
	}
}

@app_route_{{ROUTE_TAG}}_web_ref {
	path /web /web/ /web/*
	header_regexp Referer ^https?://[^/]+{{BASE}}(?:/|$)
}
route @app_route_{{ROUTE_TAG}}_web_ref {
	authorize with torrent_apps_policy
	replace "\"/web/\"" "\"{{BASE}}/web/\""
	replace "\"/web/" "\"{{BASE}}/web/"
	replace "\"/web\"" "\"{{BASE}}/web\""
	replace "'/web/'" "'{{BASE}}/web/'"
	replace "'/web/" "'{{BASE}}/web/"
	replace "'/web'" "'{{BASE}}/web'"
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up Accept-Encoding identity
		header_down -Content-Length
		header_down -content-security-policy
		header_down Location ^/(.*)$ "{{BASE_SLASH}}$1"
		header_down +Set-Cookie "krate_tn={{USERNAME}}; Path=/; SameSite=Lax"
	}
}

@app_route_{{ROUTE_TAG}}_web_ck {
	path /web /web/ /web/*
	header_regexp Cookie krate_tn={{USERNAME}}
}
route @app_route_{{ROUTE_TAG}}_web_ck {
	authorize with torrent_apps_policy
	replace "\"/web/\"" "\"{{BASE}}/web/\""
	replace "\"/web/" "\"{{BASE}}/web/"
	replace "\"/web\"" "\"{{BASE}}/web\""
	replace "'/web/'" "'{{BASE}}/web/'"
	replace "'/web/" "'{{BASE}}/web/"
	replace "'/web'" "'{{BASE}}/web'"
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up Accept-Encoding identity
		header_down -Content-Length
		header_down -content-security-policy
		header_down Location ^/(.*)$ "{{BASE_SLASH}}$1"
	}
}

@app_route_{{ROUTE_TAG}}_root {
	path /api /api/* /images /images/* /cache/images /cache/images/* /stream /stream/* /stream.ts /stream.mkv /stream.mp4 /streams /streams/* /setup /ffmpeg /ffmpeg/* /openapi.json /openapi.yaml /favicon.ico /favicon.svg /device.xml /discover.json /lineup.json /lineup_status.json
	header_regexp Referer ^https?://[^/]+{{BASE}}(?:/|$)
}
route @app_route_{{ROUTE_TAG}}_root {
	authorize with torrent_apps_policy
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up -Accept-Encoding
		header_down -content-security-policy
		header_down Location ^/(.*)$ "{{BASE_SLASH}}$1"
		header_down +Set-Cookie "krate_tn={{USERNAME}}; Path=/; SameSite=Lax"
	}
}

@app_route_{{ROUTE_TAG}}_cookie {
	path /api /api/* /images /images/* /cache/images /cache/images/* /stream /stream/* /stream.ts /stream.mkv /stream.mp4 /streams /streams/* /setup /ffmpeg /ffmpeg/* /openapi.json /openapi.yaml /favicon.ico /favicon.svg /device.xml /discover.json /lineup.json /lineup_status.json
	header_regexp Cookie krate_tn={{USERNAME}}
}
route @app_route_{{ROUTE_TAG}}_cookie {
	authorize with torrent_apps_policy
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up -Accept-Encoding
		header_down -content-security-policy
		header_down Location ^/(.*)$ "{{BASE_SLASH}}$1"
	}
}
