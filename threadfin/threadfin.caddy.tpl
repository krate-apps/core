# Threadfin UI is /web/ (relative css/js). WS is /data/ and the JS hardcodes
# origin host:port/data/. Rewrite that JS; never run `replace` on /data
# (it buffers the body and breaks the WebSocket upgrade).
@app_route_{{ROUTE_TAG}}_slash {
	path {{BASE}} {{BASE_SLASH}}
}
redir @app_route_{{ROUTE_TAG}}_slash {{BASE_SLASH}}web/ 302

# Prefixed WS first — no replace, no Accept-Encoding rewrite.
@app_route_{{ROUTE_TAG}}_ws {
	path {{BASE}}/data {{BASE}}/data/*
}
route @app_route_{{ROUTE_TAG}}_ws {
	authorize with torrent_apps_policy
	uri strip_prefix {{BASE}}
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up X-Forwarded-Prefix {{BASE}}
		header_up Connection {http.request.header.Connection}
		header_up Upgrade {http.request.header.Upgrade}
		header_down -content-security-policy
	}
}

# Unpatched JS uses ws://host[:port]/data/ (empty port on :80/:443).
# Firefox WS often omits Referer; cookie is set when the UI is loaded.
@app_route_{{ROUTE_TAG}}_ws_root {
	path /data /data/*
	header_regexp Cookie krate_tf={{USERNAME}}
}
route @app_route_{{ROUTE_TAG}}_ws_root {
	authorize with torrent_apps_policy
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up Connection {http.request.header.Connection}
		header_up Upgrade {http.request.header.Upgrade}
		header_down -content-security-policy
	}
}

@app_route_{{ROUTE_TAG}}_ws_ref {
	path /data /data/*
	header_regexp Referer ^https?://[^/]+{{BASE}}(?:/|$)
}
route @app_route_{{ROUTE_TAG}}_ws_ref {
	authorize with torrent_apps_policy
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up Connection {http.request.header.Connection}
		header_up Upgrade {http.request.header.Upgrade}
		header_down -content-security-policy
	}
}

# Only rewrite the JS that builds the socket URL (and /web HTML).
@app_route_{{ROUTE_TAG}}_js {
	path {{BASE}}/js {{BASE}}/js/* {{BASE}}/web/js {{BASE}}/web/js/* {{BASE}}/web {{BASE}}/web/
}
route @app_route_{{ROUTE_TAG}}_js {
	authorize with torrent_apps_policy
	uri strip_prefix {{BASE}}
	replace "window.location.hostname + \":\" + window.location.port + \"/data/\"" "window.location.host + \"{{BASE}}/data/\""
	replace "window.location.hostname+\":\"+window.location.port+\"/data/\"" "window.location.host+\"{{BASE}}/data/\""
	replace href="/web" href="{{BASE}}/web"
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up X-Forwarded-Prefix {{BASE}}
		header_up Accept-Encoding identity
		header_down -x-webkit-csp
		header_down -content-security-policy
		header_down Location ^/(.*)$ "{{BASE_SLASH}}$1"
		header_down +Set-Cookie "krate_tf={{USERNAME}}; Path=/; SameSite=Lax"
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
		header_down -x-webkit-csp
		header_down -content-security-policy
		header_down Location ^/(.*)$ "{{BASE_SLASH}}$1"
		header_down +Set-Cookie "krate_tf={{USERNAME}}; Path=/; SameSite=Lax"
	}
}

@app_route_{{ROUTE_TAG}}_tf {
	path /web /web/* /api /api/* /css /css/* /js /js/* /img /img/* /m3u /m3u/* /xmltv /xmltv/* /stream /stream/* /images /images/* /data_images /data_images/* /download /download/* /auto /auto/* /ppv /ppv/* /discover.json /lineup.json /lineup_status.json
	header_regexp Referer ^https?://[^/]+{{BASE}}(?:/|$)
}
route @app_route_{{ROUTE_TAG}}_tf {
	authorize with torrent_apps_policy
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_down -x-webkit-csp
		header_down -content-security-policy
		header_down Location ^/(.*)$ "{{BASE_SLASH}}$1"
	}
}
