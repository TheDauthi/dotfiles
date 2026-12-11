####
# myip: print this network's public IP address.
#
# Meant to work when something on this machine is broken, so the address
# lookup relies on as little as possible: no DNS, no TLS, no proxy. It asks
# a few well-known services by IP address, over plain HTTP, with the Host
# header they need. The first answer that looks like an address wins.
#
# -v adds how the request left this machine (device, local address,
# gateway, NAT), and asks ipinfo.io about the address; that part does use
# DNS and TLS. Set IPINFO_TOKEN to use your ipinfo token.

# family  address                 Host header
# These can go stale. Each is one line; to find a fresh one (while DNS
# works): getent ahostsv4 icanhazip.com   (ahostsv6 for IPv6)
_myip_sources() {
  cat <<'SOURCES'
4  23.47.49.53             whatismyip.akamai.com
4  104.16.184.241          icanhazip.com
4  104.16.185.241          icanhazip.com
4  104.71.143.204          whatismyip.akamai.com
6  2606:4700::6810:b8f1    icanhazip.com
6  2606:4700::6810:b9f1    icanhazip.com
SOURCES
}
# (The two IPv6 entries are icanhazip's published addresses, not yet seen
# answering from an IPv6 machine. whatismyip.akamai.com has no IPv6.)

# Fetch URL with Host header $2, bypassing any configured proxy: we want
# this machine's own address, not the proxy's. curl also appends the
# request time in seconds.
_myip_fetch() {
  if command -v curl >/dev/null 2>&1; then
    curl -s -m 1 --noproxy '*' -H "Host: $2" -w ' %{time_total}' "$1"
  elif command -v wget >/dev/null 2>&1; then
    wget -q -T 1 -t 1 --no-proxy -O - --header="Host: $2" "$1"
  else
    return 1
  fi
}

# Ask the sources for family $1 (4 or 6). Prints
#   ADDRESS HOST SOURCE_IP MILLISECONDS
# for the first answer that looks like an address (milliseconds is "-"
# without curl), or nothing.
_myip_query() {
  _myip_sources | while read -r family ip host; do
    [ "$family" = "$1" ] || continue

    url="http://$ip/"
    [ "$family" = "6" ] && url="http://[$ip]/"

    out="$(_myip_fetch "$url" "$host")" || continue
    answer="$(echo "$out" | awk '{ print $1; exit }')"

    # Skip anything that isn't an address (error pages, redirects)
    case "$answer" in
      ''|*[!0-9a-fA-F.:]*) continue ;;
    esac

    ms="-"
    if command -v curl >/dev/null 2>&1; then
      ms="$(echo "$out" | awk 'END { printf "%d", $NF * 1000 }')"
    fi

    echo "$answer $host $ip $ms"
    break
  done
}

# How a packet to $2 (family $1) leaves this machine: prints
#   DEVICE LOCAL_ADDRESS GATEWAY
# with "-" for anything unknown. Linux ip(8), else BSD/macOS route(8).
_myip_egress() {
  if command -v ip >/dev/null 2>&1; then
    ip "-$1" route get "$2" 2>/dev/null | awk '
      { for (i = 1; i < NF; i++) {
          if ($i == "dev") dev = $(i + 1)
          if ($i == "src") src = $(i + 1)
          if ($i == "via") gw  = $(i + 1)
      } }
      END { print (dev ? dev : "-"), (src ? src : "-"), (gw ? gw : "-") }'
    return
  fi

  if command -v route >/dev/null 2>&1; then
    local inet_flag="" inet_word="inet"
    [ "$1" = "6" ] && { inet_flag="-inet6"; inet_word="inet6"; }

    local dev gw src
    dev="$(route -n get $inet_flag "$2" 2>/dev/null | awk '/interface:/ { print $2 }')"
    gw="$(route -n get $inet_flag "$2" 2>/dev/null | awk '/gateway:/ { print $2 }')"
    # First non-link-local address on that device
    src="$(ifconfig "$dev" 2>/dev/null | awk -v w="$inet_word" '$1 == w && $2 !~ /^fe80/ { sub(/%.*/, "", $2); print $2; exit }')"
    echo "${dev:--} ${src:--} ${gw:--}"
    return
  fi

  echo "- - -"
}

# One word for how the local address relates to the public one, plus vpn
# when the traffic leaves through a tunnel device.
_myip_describe() {
  local local_address="$1" public_address="$2" dev="$3" words

  if [ "$local_address" = "$public_address" ]; then
    words="public"
  else
    case "$local_address" in
      # 100.64.0.0/10: carrier-grade NAT space
      100.6[4-9].*|100.[7-9][0-9].*|100.1[01][0-9].*|100.12[0-7].*) words="cgnat" ;;
      *) words="nat" ;;
    esac
  fi

  case "$dev" in
    wg*|tun*|tap*|ppp*|utun*|ipsec*) words="$words vpn" ;;
  esac

  echo "$words"
}

# ipinfo.io's view of address $1, as aligned "key  value" lines
_myip_ipinfo() {
  local url="https://ipinfo.io/$1/json" json

  if command -v curl >/dev/null 2>&1; then
    if [ -n "$IPINFO_TOKEN" ]; then
      json="$(curl -s -m 3 -H "Authorization: Bearer $IPINFO_TOKEN" "$url")"
    else
      json="$(curl -s -m 3 "$url")"
    fi
  else
    json="$(wget -q -T 3 -t 1 -O - "$url")"
  fi

  if [ -z "$json" ]; then
    echo "(no answer from ipinfo.io)"
    return
  fi

  if command -v jq >/dev/null 2>&1; then
    echo "$json" | jq -r 'to_entries[] | select(.key != "ip" and .key != "readme") | "\(.key)\t\(.value)"'
  else
    # ipinfo returns a flat object, one "key": "value" per line
    echo "$json" | sed -n 's/^ *"\([^"]*\)": *"\{0,1\}\([^"]*\)"\{0,1\},\{0,1\}$/\1	\2/p' | grep -v '^ip	' | grep -v '^readme	'
  fi | awk -F '\t' '{ printf "%-9s %s\n", $1, $2 }'
}

myip() {
  local verbose="" families=""

  while [ $# -gt 0 ]; do
    case "$1" in
      -4) families="$families 4" ;;
      -6) families="$families 6" ;;
      -v) verbose=1 ;;
      -h|--help)
        cat <<HELP
myip
Usage: myip [-4|-6] [-v]

Print this network's public IP address (IPv4 unless -6). Uses no DNS, no
TLS and no proxy, so it works when those are what's broken.

  -6   ask over IPv6
  -v   also show how the request left this machine (device, local
       address, gateway, and public/nat/cgnat/vpn), plus what ipinfo.io
       says about the address. Shows IPv4 and IPv6 unless -4 or -6.
HELP
        return ;;
      *) echo "myip: unknown option $1 (see myip -h)" >&2; return 1 ;;
    esac
    shift
  done

  if ! command -v curl >/dev/null 2>&1 && ! command -v wget >/dev/null 2>&1; then
    echo "myip: needs curl or wget" >&2
    return 1
  fi

  if [ -z "$families" ]; then
    families="4"
    [ -n "$verbose" ] && families="4 6"
  fi

  local family result address host source_ip ms how rc=1 first_address=""
  # Unquoted on purpose: a space-separated list of 4 and/or 6.
  # (zsh doesn't split it by itself, hence the expansion below.)
  for family in $(echo $families); do
    result="$(_myip_query "$family")"

    if [ -z "$verbose" ]; then
      if [ -n "$result" ]; then
        echo "${result%% *}"
        rc=0
      else
        echo "myip: no IPv$family answer from any of the services in _myip_sources" >&2
      fi
      continue
    fi

    if [ -z "$result" ]; then
      printf 'v%s     no answer\n' "$family"
      continue
    fi
    rc=0

    address="$(echo "$result" | awk '{ print $1 }')"
    host="$(echo "$result" | awk '{ print $2 }')"
    source_ip="$(echo "$result" | awk '{ print $3 }')"
    ms="$(echo "$result" | awk '{ print $4 }')"
    [ -n "$first_address" ] || first_address="$address"

    local egress dev local_address gateway
    egress="$(_myip_egress "$family" "$source_ip")"
    dev="$(echo "$egress" | awk '{ print $1 }')"
    local_address="$(echo "$egress" | awk '{ print $2 }')"
    gateway="$(echo "$egress" | awk '{ print $3 }')"
    how="$(_myip_describe "$local_address" "$address" "$dev")"

    printf 'v%s     %s  %s  %s %s via %s  (%s, %s ms)\n' \
      "$family" "$address" "$how" "$dev" "$local_address" "$gateway" "$host" "$ms"
  done

  [ -n "$verbose" ] || return "$rc"

  if [ -n "$http_proxy$HTTP_PROXY$all_proxy$ALL_PROXY" ]; then
    echo "proxy  a proxy is configured in the environment; ignored"
  fi

  if [ -n "$first_address" ]; then
    _myip_ipinfo "$first_address" | sed '1s/^/ipinfo /; 2,$s/^/       /'
  fi

  return "$rc"
}
