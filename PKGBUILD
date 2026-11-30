# Maintainer: Kimiblock Moe
pkgname=portable
epoch=1
pkgver=20.2
pkgrel=3.2
epoch=1
pkgdesc="Fast, private, efficient sandbox for Linux desktop."
arch=('x86_64' 'aarch64' 'loongarch64')
url="https://github.com/Kraftland/portable"
license=(GPL-3.0-or-later)
provides=(portable)
groups=()
options=()

depends=(
	libseccomp
	"zenity"
	"xdg-dbus-proxy"
	"bubblewrap"
	"glibc"
	"xdg-desktop-portal-impl"
	libgcc
	"systemd-libs"
)

optdepends=(
	'at-spi2-core: accessibility'
	'orca: screen reader'
	'netsock: Per-app firewall'
	'stashpak: Install Portable packages with ease'
	'bawn: Transient sandbox generator'
)

makedepends+=(
	"libarchive"
	"git"
	"go"
	"rust"
)

checkdepends=()

source=(portable::git+https://github.com/Kraftland/portable.git#tag=${pkgver}
	portable-share-ipc.patch)

md5sums=('9e30730c2cb9390be878fa2e0cae6da1'
	'13a8fbee98f6b23d218bce02b6b4f7b6')

function prepare() {
	cd "${srcdir}/portable"
	# Add per-app advanced.share_ipc option so X11 MIT-SHM works (WeChat 4.1.13 freezes without it)
	patch -Np1 -i "${srcdir}/portable-share-ipc.patch"
}

function build() {
	cd "${srcdir}/portable"
	export srcdir
	lib/build.sh
}

function package() {
	export srcdir
	export pkgdir
	cd "${srcdir}/portable"
	lib/package.sh

	rm "${pkgdir}/usr/bin/portable-packer" || true
}
