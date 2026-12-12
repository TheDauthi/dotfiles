# rename should be the perl rename (rename 's/foo/bar/' *). RHEL and Fedora
# ship util-linux's simpler rename under that name; the perl one (EPEL) is
# installed as prename.
if command -v prename >/dev/null 2>&1; then
  _shellrc_default_alias rename prename
fi
