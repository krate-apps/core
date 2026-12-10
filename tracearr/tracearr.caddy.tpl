# Tracearr owns BASE_PATH itself: it strips the prefix, injects <base href>,
# and redirects "/" → "{{BASE}}/". Caddy must NOT strip_prefix or rewrite
# Location, or the browser lands on {{BASE}}{{BASE}} (module MIME text/html).
@app_route_{{ROUTE_TAG}}_slash {
	path {{BASE}}
}
redir @app_route_{{ROUTE_TAG}}_slash {{BASE_SLASH}} 302

@app_route_{{ROUTE_TAG}} {
	path {{BASE}} {{BASE_SLASH}} {{BASE_SLASH}}*
}
route @app_route_{{ROUTE_TAG}} {
	authorize with torrent_apps_policy
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up X-Forwarded-Prefix {{BASE}}
		header_up -Accept-Encoding
		header_down -x-webkit-csp
		header_down -content-security-policy
	}
}

@app_route_{{ROUTE_TAG}}_sio {
	path /socket.io /socket.io/*
	header_regexp Referer ^https?://[^/]+{{BASE}}(?:/|$)
}
route @app_route_{{ROUTE_TAG}}_sio {
	authorize with torrent_apps_policy
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up -Accept-Encoding
		header_down -content-security-policy
	}
}
