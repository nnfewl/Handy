# Prebuilt Arch Linux package for Handy, from the nnfewl/Handy fork pipeline.
# CI compiles each upstream release in an archlinux:base-devel container and
# publishes it as a GitHub release; this PKGBUILD only downloads and installs
# that tarball. pkgver/pkgrel/sha256sums are bumped automatically by CI.

pkgname=handy-fork-bin
pkgver=0.10.3
pkgrel=1
pkgdesc='Offline, open source speech-to-text app (prebuilt for Arch by the nnfewl/Handy fork)'
arch=('x86_64')
url='https://github.com/nnfewl/Handy'
license=('MIT')
provides=("handy=${pkgver}")
conflicts=('handy' 'handy-bin')
depends=('alsa-lib'
         'cairo'
         'dbus'
         'gdk-pixbuf2'
         'glib2'
         'glibc'
         'gtk3'
         'gtk-layer-shell'
         'hicolor-icon-theme'
         'libayatana-appindicator'
         'libgcc'
         'libsoup3'
         'libstdc++'
         'libssl.so=4-64'
         'vulkan-icd-loader'
         'webkit2gtk-4.1')
optdepends=('wtype: paste on Wayland'
            'dotool: paste on Wayland/X11 via uinput'
            'ydotool: paste on Wayland/X11 via uinput'
            'xdotool: paste on X11'
            'wl-clipboard: clipboard access on Wayland'
            'kwtype-git: paste on KDE Plasma')
source=("handy-${pkgver}-${pkgrel}-arch-x86_64.tar.zst::https://github.com/nnfewl/Handy/releases/download/linux-v${pkgver}/handy-${pkgver}-arch-x86_64.tar.zst")
sha256sums=('247dba53a37482fd45c81a4fba52a99e1c3ab1e9d6846fbe6be0813be59c00b4')
options=(!debug !strip)

package() {
    cp -a "$srcdir/usr" "$pkgdir/"
}
