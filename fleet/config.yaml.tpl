# Krate-managed Fleet config. Gateways (qBittorrent / Deluge / Transmission) are
# registered in the UI (Settings → Clients); passwords live in SQLite under data_dir.
listen:
  host: 127.0.0.1
  port: {{PORT}}

rtorrent:
  # Empty until rTorrent is installed; activate sets the SCGI socket path.
  address: ""
  download_roots:
    - {{MEDIAS_DIR}}

tools:
  mktorrent: /usr/local/bin/mktorrent
  dumptorrent: /usr/local/bin/dumptorrent

auth:
  disable: false
  secure_cookies: true

buckets:
  official_path: {{OFFICIAL_BUCKET}}
  disable_official: false

install_prefix: {{INSTALL_DIR}}

updates:
  github_repo: krate-apps/fleet
  asset_pattern: fleet-*-linux-amd64.tgz

data_dir: {{DATA_DIR}}
log_level: info
