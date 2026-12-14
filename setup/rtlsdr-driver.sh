#!/usr/bin/env bash
# Builds librtlsdr from osmocom at a release that knows the RTL-SDR Blog V4L,
# which the Ubuntu 26.04 package (2.0.2) does not. It is installed under
# /usr/local/lib/aarch64-linux-gnu, which the dynamic linker searches before
# /usr/lib/aarch64-linux-gnu, so the packaged SoapySDR module loads it.
# Runs as root and can be run again.
#
#   setup/rtlsdr-driver.sh
set -euo pipefail

RTLSDR_REPO=https://gitea.osmocom.org/sdr/rtl-sdr.git
RTLSDR_VERSION=v2.0.3
RTLSDR_LIBDIR=lib/$(gcc -print-multiarch)

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

git clone --quiet --depth 1 --branch "$RTLSDR_VERSION" "$RTLSDR_REPO" "$work/src"
cmake -S "$work/src" -B "$work/build" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr/local \
    -DCMAKE_INSTALL_LIBDIR="$RTLSDR_LIBDIR" \
    -DDETACH_KERNEL_DRIVER=ON
cmake --build "$work/build"
cmake --install "$work/build"
ldconfig

printf 'blacklist dvb_usb_rtl28xxu\n' > /etc/modprobe.d/radio-os-rtlsdr.conf
