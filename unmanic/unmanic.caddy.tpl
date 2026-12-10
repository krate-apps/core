# Unmanic is hardcoded at /unmanic. Public URL is {{BASE}}.
# Strip {{USER_PREFIX}} only. Cookie krate_um marks this user's native /unmanic.
@app_route_{{ROUTE_TAG}}_slash {
	path {{BASE}} {{BASE_SLASH}}
}
redir @app_route_{{ROUTE_TAG}}_slash {{BASE_SLASH}}ui/dashboard/ 302

@app_route_{{ROUTE_TAG}}_ui {
	path {{BASE}}/ui {{BASE}}/ui/* {{BASE}}/js {{BASE}}/js/* {{BASE}}/css {{BASE}}/css/*
}
route @app_route_{{ROUTE_TAG}}_ui {
	authorize with torrent_apps_policy
	uri strip_prefix {{USER_PREFIX}}
	replace "\"/unmanic/\"" "\"{{BASE}}/\""
	replace "\"/unmanic/" "\"{{BASE}}/"
	replace "\"/unmanic\"" "\"{{BASE}}\""
	replace "'/unmanic/'" "'{{BASE}}/'"
	replace "'/unmanic/" "'{{BASE}}/"
	replace "'/unmanic'" "'{{BASE}}'"
	replace href=/unmanic/ href={{BASE}}/
	replace src=/unmanic/ src={{BASE}}/
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up Accept-Encoding identity
		header_down -Content-Length
		header_down -x-webkit-csp
		header_down -content-security-policy
		header_down Location ^/unmanic(.*)$ "{{BASE}}$1"
		header_down +Set-Cookie "krate_um={{USERNAME}}; Path=/; SameSite=Lax"
	}
}

@app_route_{{ROUTE_TAG}} {
	path {{BASE_SLASH}}*
}
route @app_route_{{ROUTE_TAG}} {
	authorize with torrent_apps_policy
	uri strip_prefix {{USER_PREFIX}}
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up Connection {http.request.header.Connection}
		header_up Upgrade {http.request.header.Upgrade}
		header_down -x-webkit-csp
		header_down -content-security-policy
		header_down Location ^/unmanic(.*)$ "{{BASE}}$1"
		header_down +Set-Cookie "krate_um={{USERNAME}}; Path=/; SameSite=Lax"
	}
}

@app_route_{{ROUTE_TAG}}_internal {
	path /unmanic /unmanic/*
	header_regexp Cookie krate_um={{USERNAME}}
}
route @app_route_{{ROUTE_TAG}}_internal {
	authorize with torrent_apps_policy
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up Connection {http.request.header.Connection}
		header_up Upgrade {http.request.header.Upgrade}
		header_down -content-security-policy
		header_down Location ^/unmanic(.*)$ "{{BASE}}$1"
		header_down +Set-Cookie "krate_um={{USERNAME}}; Path=/; SameSite=Lax"
	}
}

@app_route_{{ROUTE_TAG}}_home {
	path /ui/dashboard /ui/dashboard/
	header_regexp Cookie krate_um={{USERNAME}}
}
redir @app_route_{{ROUTE_TAG}}_home {{BASE_SLASH}}ui/dashboard/ 302
