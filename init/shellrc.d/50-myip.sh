####
# myip: print this network's public IP address.
#
# Meant to work when something on this machine is broken, so it relies on
# as little as possible: no DNS and no TLS. It asks a few well-known
# services by IP address, over plain HTTP, with the Host header they need.
# The first answer that looks like an address wins.
#
# These addresses can go stale. Each is one line below; to find a fresh
# one (while DNS works): getent ahostsv4 icanhazip.com
_myip_sources() {
  cat <<'SOURCES'
23.47.49.53     whatismyip.akamai.com
104.16.184.241  icanhazip.com
104.16.185.241  icanhazip.com
104.71.143.204  whatismyip.akamai.com
SOURCES
}

# Fetch http://IP/ with the given Host header; curl, else wget
_myip_fetch() {
  if command -v curl >/dev/null 2>&1; then
    curl -s -m 5 -H "Host: $2" "http://$1/"
  elif command -v wget >/dev/null 2>&1; then
    wget -q -T 5 -t 1 -O - --header="Host: $2" "http://$1/"
  else
    return 1
  fi
}

myip() {
  if [ "$1" = "-h" ] || [ "$1" = "--help" ]; then
    cat <<HELP
myip
Usage: myip

Print this network's public IP address. Uses no DNS and no TLS, so it
works when name resolution or certificates are what's broken.
HELP
    return
  fi

  if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
    echo "myip: needs curl or wget" >&2
    return 1
  fi

  local address
  address="$(
    _myip_sources | while read -r ip host; do
      answer="$(_myip_fetch "$ip" "$host" | tr -d '[:space:]')"
      # Skip anything that isn't an address (error pages, redirects)
      case "$answer" in
        ''|*[!0-9a-fA-F.:]*) continue ;;
      esac
      echo "$answer"
      break
    done
  )"

  if [ -z "$address" ]; then
    echo "myip: no answer from any of the services in _myip_sources" >&2
    return 1
  fi

  echo "$address"
}
