####
# Find project directory
pj() {
  if [[ "$1" == "-h" || "$1" == "--help" ]]; then cat <<HELP
pj
Usage: pj [ base ]

Finds the first path upwards that contains [ base ] (default .git)
and prints it. If none is found, prints "." so that cd "$(pj)" stays
where it is.
HELP
    return
  fi
  local base=${1:-.git}
  local PT=$(pwd)
  while [[ "$PT" != "" && ! -e "$PT/$base" ]]; do
    PT=${PT%/*}
  done

  if [ "$PT" ]; then
    echo "$PT"
  else
    echo "."
  fi
}
