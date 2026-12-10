# Autopulse serves its web interface below /ui/.
@app_route_{{ROUTE_TAG}}_root {
	path {{BASE}} {{BASE_SLASH}}
}
redir @app_route_{{ROUTE_TAG}}_root {{BASE_SLASH}}ui/ 302

@app_route_{{ROUTE_TAG}} {
	path {{BASE_SLASH}}*
}
route @app_route_{{ROUTE_TAG}} {
	reverse_proxy 127.0.0.1:{{PORT}} {
		flush_interval -1
		header_up Host {host}
		header_up Accept-Encoding identity
		header_down -x-webkit-csp
		header_down -content-security-policy
	}
}
