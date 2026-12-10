# Shelfmark receives the complete Krate path configured through URL_BASE.
@app_route_{{ROUTE_TAG}}_slash {
	path {{BASE}}
}
redir @app_route_{{ROUTE_TAG}}_slash {{BASE_SLASH}} 302

@app_route_{{ROUTE_TAG}} {
	path {{BASE_SLASH}}*
}
route @app_route_{{ROUTE_TAG}} {
	authorize with torrent_apps_policy
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
	}
}
