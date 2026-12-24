#!/bin/sh

set -eu

ARCH=$(uname -m)
VERSION=$(cat ~/version)
export ARCH VERSION
export OUTPATH=./dist
export ADD_HOOKS="self-updater.hook"
export UPINFO="gh-releases-zsync|${GITHUB_REPOSITORY%/*}|${GITHUB_REPOSITORY#*/}|latest|*$ARCH.AppImage.zsync"
export ICON=/usr/share/pixmaps/dupeguru.png
export DESKTOP=/usr/share/applications/dupeguru.desktop
export DEPLOY_PYTHON=1
export DEPLOY_QT=1
export QT_DIR=qt5
# Preserve hardware acceleration by forwarding GL/driver loading to the host.
export USE_HOST_DRIVERS=1
export STARTUPWMCLASS=dupeguru

PY_BIN=$(command -v python)
PY_SITE=$("$PY_BIN" -c 'import sysconfig; print(sysconfig.get_path("purelib"))')
PY_STDLIB=$("$PY_BIN" -c 'import sysconfig; print(sysconfig.get_path("platstdlib"))')

# Deploy dependencies. dupeGuru is a Python/PyQt5 application, so besides the
# launcher pass the Qt5/PyQt5 libraries and native Python modules explicitly;
# their shared-library dependencies are otherwise missed by ldd.
set -- /usr/bin/dupeguru \
       /usr/lib/libQt5Core.so* \
       /usr/lib/libQt5Gui.so* \
       /usr/lib/libQt5Widgets.so* \
       /usr/lib/libQt5DBus.so* \
       /usr/lib/libQt5XcbQpa.so*

for f in \
	"$PY_SITE"/PyQt5/QtCore.abi3.so \
	"$PY_SITE"/PyQt5/QtGui.abi3.so \
	"$PY_SITE"/PyQt5/QtWidgets.abi3.so \
	"$PY_SITE"/PyQt5/sip.cpython-*.so \
	"$PY_STDLIB"/lib-dynload/_ssl*.so \
	"$PY_STDLIB"/lib-dynload/_hashlib*.so \
	"$PY_STDLIB"/lib-dynload/_sqlite3*.so \
	"$PY_SITE"/xxhash/*.so
do
	if [ -e "$f" ]; then
		set -- "$@" "$f"
	fi
done

quick-sharun "$@"

PY_LIB_DEPLOYED=$(echo ./AppDir/lib/python3.*)
SITE_DEPLOYED="$PY_LIB_DEPLOYED/site-packages"

# dupeGuru only imports QtCore, QtGui and QtWidgets from PyQt5. Drop the other
# bindings, designer tools and type stubs to save space.
for f in "$SITE_DEPLOYED"/PyQt5/Qt*.abi3.so \
         "$SITE_DEPLOYED"/PyQt5/Qt.abi3.so \
         "$SITE_DEPLOYED"/PyQt5/_*.abi3.so
do
	[ -e "$f" ] || continue
	case "${f##*/}" in
		QtCore.abi3.so|QtGui.abi3.so|QtWidgets.abi3.so) ;;
		*) rm -f "$f" ;;
	esac
done
rm -f "$SITE_DEPLOYED"/PyQt5/pylupdate*.so "$SITE_DEPLOYED"/PyQt5/pyrcc*.so
rm -rf "$SITE_DEPLOYED"/PyQt5/uic \
       "$SITE_DEPLOYED"/PyQt5/pylupdate_main.py \
       "$SITE_DEPLOYED"/PyQt5/pyrcc_main.py
find "$SITE_DEPLOYED/PyQt5" -type f \
	\( -name '*.pyi' -o -name '*.pyc' -o -name 'py.typed' \) -delete

# Keep only the Python packages needed at runtime, dropping pip, setuptools and
# their dependencies that were only present to fetch/build dupeGuru. Keep
# dist-info metadata because semantic_version reads its version via
# importlib.metadata.
find "$SITE_DEPLOYED" -mindepth 1 -maxdepth 1 \
	! -name PyQt5 \
	! -name distro \
	! -name distro.py \
	! -name mutagen \
	! -name polib \
	! -name polib.py \
	! -name semantic_version \
	! -name send2trash \
	! -name xxhash \
	! -name '*.dist-info' \
	-exec rm -rf {} +

rm -rf "$PY_LIB_DEPLOYED"/ensurepip "$PY_LIB_DEPLOYED"/tkinter
find "$PY_LIB_DEPLOYED" -type d -name __pycache__ -prune -exec rm -rf {} + 2>/dev/null || true

# Install the application tree in the bundled layout.
mkdir -p ./AppDir/share
cp -a /usr/share/dupeguru ./AppDir/share/dupeguru

# Sanity checks
test -x ./AppDir/bin/dupeguru
grep -q 'share/dupeguru/run.py' ./AppDir/bin/dupeguru
test -x ./AppDir/bin/python3
ls ./AppDir/lib/libQt5Core.so* >/dev/null
ls ./AppDir/lib/libQt5Gui.so* >/dev/null
ls ./AppDir/lib/libQt5Widgets.so* >/dev/null
find ./AppDir -name 'libqxcb.so' | grep -q .
test -f "$SITE_DEPLOYED/PyQt5/QtCore.abi3.so"
test -f "$SITE_DEPLOYED/PyQt5/QtGui.abi3.so"
test -f "$SITE_DEPLOYED/PyQt5/QtWidgets.abi3.so"
ls "$SITE_DEPLOYED"/PyQt5/sip.cpython-*.so >/dev/null
! test -e "$SITE_DEPLOYED/PyQt5/QtSvg.abi3.so"
! test -e "$SITE_DEPLOYED/PyQt5/QtNetwork.abi3.so"
! test -d "$SITE_DEPLOYED/PyQt5/uic"
test -d "$SITE_DEPLOYED/distro"
test -d "$SITE_DEPLOYED/mutagen"
test -d "$SITE_DEPLOYED/semantic_version"
test -d "$SITE_DEPLOYED/send2trash"
find "$SITE_DEPLOYED" -maxdepth 1 -name '*semantic_version*.dist-info' | grep -q .
ls "$SITE_DEPLOYED"/xxhash/*.so >/dev/null
ls "$PY_LIB_DEPLOYED"/lib-dynload/_ssl*.so >/dev/null
ls "$PY_LIB_DEPLOYED"/lib-dynload/_hashlib*.so >/dev/null
ls "$PY_LIB_DEPLOYED"/lib-dynload/_sqlite3*.so >/dev/null
ls ./AppDir/lib/libssl.so* >/dev/null
ls ./AppDir/lib/libcrypto.so* >/dev/null
ls ./AppDir/lib/libsqlite3.so* >/dev/null
test -f ./AppDir/share/dupeguru/run.py
test -f ./AppDir/share/dupeguru/qt/dg_rc.py
ls ./AppDir/share/dupeguru/core/pe/_block*.so >/dev/null
ls ./AppDir/share/dupeguru/core/pe/_cache*.so >/dev/null
ls ./AppDir/share/dupeguru/qt/pe/_block_qt*.so >/dev/null
test -f ./AppDir/share/dupeguru/locale/de/LC_MESSAGES/ui.mo
test -f ./AppDir/share/dupeguru/locale/de/LC_MESSAGES/core.mo
test -f ./AppDir/share/dupeguru/locale/de/LC_MESSAGES/columns.mo
test -f ./AppDir/share/dupeguru/core/__init__.py
! test -e ./AppDir/share/dupeguru/core/tests
grep -q '^StartupWMClass=dupeguru' ./AppDir/*.desktop

# Turn AppDir into AppImage
quick-sharun --make-appimage

# Test the final app
quick-sharun --test ./dist/*.AppImage
