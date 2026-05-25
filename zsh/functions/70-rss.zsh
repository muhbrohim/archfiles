# RSS readers via `nom`. Config files live at ~/.config/nom/*.yml.
# Drop your own yt.yml / berita.yml / news.yml there.

_nom_run() {
    require_cmd nom "$1" || return
    local cfg="$HOME/.config/nom/$2"
    if [ ! -f "$cfg" ]; then
        print -u2 -- "$1: config not found: $cfg"
        return 1
    fi
    nom -c "$cfg"
}

yt()     { _nom_run yt     yt.yml; }
berita() { _nom_run berita berita.yml; }
news()   { _nom_run news   news.yml; }
