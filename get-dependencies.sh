#!/bin/sh

set -eu

ARCH=$(uname -m)

echo "Installing package dependencies..."
echo "---------------------------------------------------------------"
pacman -Syu --noconfirm \
	base-devel             \
	ca-certificates-mozilla \
	desktop-file-utils     \
	git                    \
	hicolor-icon-theme     \
	python                 \
	python-pip             \
	python-pyqt5           \
	python-pyqt5-sip       \
	python-setuptools

echo "Installing debloated packages..."
echo "---------------------------------------------------------------"
get-debloated-pkgs --add-common --prefer-nano

echo "Building dupeGuru from source..."
echo "---------------------------------------------------------------"
git clone --depth 1 https://github.com/arsenetar/dupeguru.git ./dupeguru
(
	cd ./dupeguru

	VERSION=$(sed -n 's/^__version__ = "\(.*\)"/\1/p' core/__init__.py)
	test -n "$VERSION"
	echo "$VERSION" > ~/version

	# Install the runtime dependencies inside the version ranges declared
	# upstream. Arch's python-send2trash and python-xxhash are newer than the
	# upper bounds allowed by dupeGuru, so install them with pip.
	python -m pip install \
		--break-system-packages \
		--no-cache-dir \
		--prefix=/usr \
		'distro>=1.8.0,<2.0.0' \
		'mutagen>=1.46.0,<2.0.0' \
		'polib>=1.1.0,<2.0.0' \
		'semantic-version>=2.0.0,<3.0.0' \
		'Send2Trash>=1.8.2,<2.0.0' \
		'xxhash>=3.0.0,<4.0.0'

	# Build the native extensions, compile translations and generate the Qt
	# resource module (the equivalent of upstream build.py --modules/--loc).
	python setup.py build_ext --inplace
	python -c 'from hscommon import loc; loc.compile_all_po("locale")'
	pyrcc5 qt/dg.qrc > qt/dg_rc.py

	# Install the application using the upstream directory layout, without
	# tests, source PO/POT files or Python bytecode caches.
	install -d /usr/share/dupeguru
	cp -a core hscommon qt /usr/share/dupeguru/
	cp -a locale /usr/share/dupeguru/locale
	find /usr/share/dupeguru/locale -type f ! -name '*.mo' -delete
	install -m755 run.py /usr/share/dupeguru/run.py
	rm -rf /usr/share/dupeguru/core/tests /usr/share/dupeguru/hscommon/tests
	find /usr/share/dupeguru -type d -name '__pycache__' -prune -exec rm -rf {} +
	find /usr/share/dupeguru -type f -name '*.py[co]' -delete

	install -Dm644 pkg/dupeguru.desktop /usr/share/applications/dupeguru.desktop
	install -Dm644 images/dgse_logo_128.png /usr/share/pixmaps/dupeguru.png

	# Locate the application relative to the AppImage mount at runtime. The
	# upstream symlink to /usr/share/dupeguru/run.py would point outside the
	# AppImage, so use a launcher that resolves the bundled Python and tree.
	cat > /usr/bin/dupeguru <<'EOF'
#!/bin/sh
APPDIR="${SHARUN_DIR:-${APPDIR:-$(CDPATH= cd "$(dirname "$0")/.." && pwd)}}"
export APPDIR
export QT_PLUGIN_PATH="${APPDIR}/lib/qt/plugins"
exec "${APPDIR}/bin/python3" "${APPDIR}/share/dupeguru/run.py" "$@"
EOF
	chmod 755 /usr/bin/dupeguru
)
