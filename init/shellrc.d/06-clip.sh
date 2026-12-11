# Try to figure out the right clipboard and use it
case "$OSTYPE" in

linux*)
  # If you're on WSL (1 or 2), forget all x-windows stuff.
  # WSL1 reports "Microsoft" in the kernel release, WSL2 "microsoft".
  if uname -r | grep -qi microsoft; then
    ##### - We should just have the user to install win32yank
    CLIPBOARD_TYPE='WINDOWS'
    _clip_exe="$(PATH="$PATH:/mnt/c/Windows/System32" command -v clip.exe)"
    [ -n "$_clip_exe" ] && alias clip="$_clip_exe"
    unset _clip_exe
    return
  fi

  # You may have xsel or xclip installed. Choose the one that's there.
  # Paste is pbpaste only: an alias named "paste" would shadow coreutils paste(1).
  if command -v xsel >/dev/null 2>&1; then
    CLIPBOARD_TYPE='X'
    alias clip='xsel --clipboard --input'
    alias pbpaste='xsel --clipboard --output'
  elif command -v xclip >/dev/null 2>&1; then
    CLIPBOARD_TYPE='X'
    alias clip='xclip -selection clipboard'
    alias pbpaste='xclip -selection clipboard -o'
  fi

  alias pbcopy='clip'
  ;;
esac
