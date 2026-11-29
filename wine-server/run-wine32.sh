#!/bin/bash
# Run classic (non-WoW64) 32-bit Wine using workspace-local i386 runtime libs,
# bind-mounted into place inside a private mount namespace. No system install.
exec unshare -rm bash -c '
  mount --make-rprivate /
  mount --bind "/home/hatch/workspace/phong-than-offline/wine-server/i386root/usr/lib/i386-linux-gnu" /usr/lib/i386-linux-gnu || exit 9
  mount --bind "/home/hatch/workspace/phong-than-offline/wine-server/i386root/usr/lib/i386-linux-gnu/ld-linux.so.2" /usr/lib/ld-linux.so.2 || exit 9
  exec "$@"
' _ "$@"
