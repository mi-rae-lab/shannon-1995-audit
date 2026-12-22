# Bash. Run "source ./activate-lean.sh" in this project's root.
# This only affects the current terminal session.
_shannon_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
_shannon_prefix="$_shannon_root/.lean-local/lean-4.37.1-linux"
if [[ -x "$_shannon_prefix/bin/lean" ]]; then
  case ":$PATH:" in
    *":$_shannon_prefix/bin:"*) ;;
    *) export PATH="$_shannon_prefix/bin:$PATH" ;;
  esac
  export LEAN_SYSROOT="$_shannon_prefix"
else
  printf '%s\n' 'Local compiler not found. Install leanprover/lean4:v4.37.1 with elan first.' >&2
  unset _shannon_root _shannon_prefix
  return 1
fi
unset _shannon_root _shannon_prefix
