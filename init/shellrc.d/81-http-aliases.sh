# One of @janmoesen's ProTips: GET/HEAD/POST/... URL, as in
# "GET https://example.com". Uses lwp-request (libwww-perl) when it's
# installed, otherwise curl, which every machine has. As with lwp-request,
# POST and PUT send stdin as the request body.
if command -v lwp-request >/dev/null 2>&1; then
  for method in GET HEAD POST PUT DELETE TRACE OPTIONS; do
    _shellrc_default_alias "$method" "lwp-request -m '$method'"
  done
else
  _http_request() {
    local method="$1"
    shift

    case "$method" in
      HEAD)     curl -sS -I "$@" ;;
      POST|PUT) curl -sS -X "$method" --data-binary @- "$@" ;;
      *)        curl -sS -X "$method" "$@" ;;
    esac
  }

  for method in GET HEAD POST PUT DELETE TRACE OPTIONS; do
    _shellrc_default_alias "$method" "_http_request $method"
  done
fi
unset method

# Pretty-print JSON: jq when it's there, python3 otherwise
if command -v jq >/dev/null 2>&1; then
  _shellrc_default_alias json 'jq .'
else
  _shellrc_default_alias json 'python3 -m json.tool'
fi
