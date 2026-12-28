#!/bin/bash
#desktop=gnome
#  mkdir -p /scratch; truncate -s 50G /scratch/d12image.img
#  kvm -vga virtio -hdd /scratch/d12image.img -cdrom ~/Downloads/dabien-gnome-amd64-20241001.iso -m 8024 -smp 5 -bios /usr/share/qemu/OVMF.fd
#   -- install the iso on the d12image.img
#   -- modify /usr/sbin/dabien-trixie.sh and run it as root with your favorite desktop as argument, e.g. gnome
#   --- get the iso: sudo fdisk -lu /ssratch/d12image.img
#   ---              sudo losetup -o 316669952 /dev/loop0 /scratch/d12image-chen.img
#   ---              sudo mkdir /tmp/1 ; sudo mount /dev/loop0 /tmp/1; ls /tmp/1/home/bruger/liveimages-trixie

# be sure umask allows others than root to login to chrooti env...
umask 002

desktop=$1
mount -o remount,exec,dev /home
export HOME=/home/liveimagesmint
dpkg -l cryptsetup 1>/dev/null 2>/dev/null || (echo cryptsetup not installed && exit -1)
dpkg -l curl 1>/dev/null 2>/dev/null || (echo curl not installed && exit -1)
dpkg -l grub-efi-amd64 1>/dev/null 2>/dev/null || (echo grub-efi-amd64 not installed && exit -1)
dpkg -l live-build 1>/dev/null 2>/dev/null || (echo live-build not installed && exit -1)
mkdir -p $HOME/liveimages-trixie/dabienkey
cd $HOME/liveimages-trixie/dabienkey
mkdir -p $desktop
cd $desktop/
lb clean --binary
lb config --distribution trixie
lb config -a amd64 --parent-archive-areas "main contrib non-free non-free-firmware" --archive-areas "main contrib non-free non-free-firmware" --bootappend-live "/live/vmlinuz boot=live live-config live-media-path=/live locales=da_DK.UTF-8 keyboard-layouts=dk persistence persistence-encryption=luks" --security true --debian-installer none
echo '! Packages Priority standard' > config/package-lists/standard.list.chroot
case $desktop in
cinnamon)  
  echo task-mate-desktop task-danish task-danish-desktop >> config/package-lists/desktop.list.chroot
  ;;
*)
  echo only cinnamon
  exit 1
  ;;
esac  


cat <<EOF > config/includes.installer/preseed.cfg
### Localization
# Preseeding only locale sets language, country and locale.
d-i debian-installer/locale string da_DK
EOF

echo plymouth plymouth-themes >> config/package-lists/installer.list.chroot
echo firmware-misc-nonfree >> config/package-lists/installer.list.chroot
echo x2goclient x2goserver >> config/package-lists/installer.list.chroot
echo gparted >> config/package-lists/installer.list.chroot
echo systemd-cryptsetup >> config/package-lists/installer.list.chroot
echo calamares calamares-settings-debian  >> config/package-lists/installer.list.chroot
echo gnome-software-plugin-flatpak flatpak  >> config/package-lists/installer.list.chroot
echo rsync net-tools cryptsetup cryptsetup-initramfs >> config/package-lists/installer.list.chroot
echo git gufw ufw >> config/package-lists/installer.list.chroot
echo myspell-da myspell-fr myspell-es myspell-nb  myspell-fo myspell-et myspell-nn  >> config/package-lists/installer.list.chroot
echo keepassx >> config/package-lists/installer.list.chroot
echo vlc x264 >> config/package-lists/installer.list.chroot
echo cups >> config/package-lists/installer.list.chroot
echo postfix >> config/package-lists/installer.list.chroot
echo tigervnc-viewer tigervnc-standalone-server >> config/package-lists/installer.list.chroot
echo network-manager-openconnect-gnome openconnect >> config/package-lists/installer.list.chroot
echo chromium chromium-l10n >> config/package-lists/installer.list.chroot
echo meld emacs vim-gtk3  >> config/package-lists/installer.list.chroot
echo yad libgnome-menu-3-dev gir1.2-gmenu-3.0 >> config/package-lists/installer.list.chroot
echo live-build >> config/package-lists/installer.list.chroot
echo snapd >> config/package-lists/installer.list.chroot
export imagever=`ls /usr/lib/modules | sort -rn | head -1`
echo linux-headers-${imagever}  >> config/package-lists/installer.list.chroot
echo broadcom-sta-dkms  >> config/package-lists/installer.list.chroot
echo firmware-amd-graphics firmware-iwlwifi  >> config/package-lists/installer.list.chroot
echo gthumb >> config/package-lists/installer.list.chroot
echo libcurl4 libssl3 >> config/package-lists/installer.list.chroot
echo zenity xterm syslinux >> config/package-lists/installer.list.chroot
echo memtester >> config/package-lists/installer.list.chroot
#echo zenity xterm syslinux grub-efi-amd64 >> config/package-lists/installer.list.chroot

#echo rsync rsnapshot net-tools cryptsetup ecryptfs-utils >> config/package-lists/installer.list.chroot
#echo meld vim-gnome emacs  >> config/package-lists/installer.list.chroot
#echo python-mathgl >> config/package-lists/installer.list.chroot
lb config -a amd64 --parent-archive-areas "main contrib non-free non-free-firmware" --archive-areas "main contrib non-free non-free-firmware" --bootappend-live "/live/vmlinuz boot=live live-config live-media-path=/live locales=da_DK.UTF-8 keyboard-layouts=dk persistence persistence-encryption=luks" --security true --debian-installer none

wget --no-check-certificate -O opendcdiag https://drive.google.com/file/d/1v1AXEcucn4G_7nIgqTmZAsP6XBeqEbUc/view?usp=sharing

if [ "$desktop" = "cinnamon" ]; then
wget  "https://drive.google.com/uc?export=download&id=1izqEi5sVFKd9daIiEwqevFvxF5mPzwfn" -O skel.tgz
wget -O make-persistence.deb --no-check-certificate https://raw.githubusercontent.com/linuxuser42/dabien/refs/heads/master/make-persistence.deb
wget -O make-bootstrap.deb --no-check-certificate https://raw.githubusercontent.com/linuxuser42/dabien/refs/heads/master/make-bootstrap.deb
echo octave-control octave-image octave-io octave-optim octave-signal octave-statistics octave-arduino audacity >> config/package-lists/installer.list.chroot
fi
if [ "$desktop" = "xfce" ]; then
wget "https://drive.google.com/uc?export=download&id=1fXzMdXFSoF011tM_QWmMMDameysU8oQ-" -O skel.tgz
fi
curl  "https://drive.usercontent.google.com/download?id={1v1AXEcucn4G_7nIgqTmZAsP6XBeqEbUc}&confirm=xxx" -o opendcdiag
wget --no-check-certificate -O dabien_live_usb.sh https://raw.githubusercontent.com/linuxuser42/dabien/master/dabien_live_usb.sh
wget --no-check-certificate -O dabien_live_sda.sh https://raw.githubusercontent.com/linuxuser42/dabien/master/dabien_live_sda.sh
wget --no-check-certificate -O dabien-trixie.sh https://raw.githubusercontent.com/linuxuser42/dabien/master/dabien-trixie.sh
mkdir -p config/bootloaders/grub-pc/
wget --no-check-certificate -O config/bootloaders/grub-pc/splash.png https://raw.githubusercontent.com/linuxuser42/dabien/master/splash.dabien.png
rm -rf /tmp/untar
mkdir /tmp/untar
tar -C /tmp/untar/ -xvzf skel.tgz
rm -rf config/includes.chroot/*
mkdir -p config/includes.chroot 
mkdir -p config/includes.chroot/usr/sbin
cp -rT /tmp/untar config/includes.chroot
cp $0 config/includes.chroot/usr/sbin
cp dabien_live_usb.sh config/includes.chroot/usr/sbin && chmod +rx config/includes.chroot/usr/sbin/dabien_live_usb.sh
cp make-persistence.deb make-bootstrap.deb config/includes.chroot/ 
cp -rT /tmp/untar2/home/user config/includes.chroot/etc/skel
mkdir -p config/includes.chroot/etc/cryptsetup-initramfs
cat <<EOF >config/includes.chroot/etc/cryptsetup-initramfs/conf-hook 
CRYPTSETUP=y
EOF

mkdir -p config/archives

cat << 'EOFMINT' > config/hooks/normal/010-mint-key.hook.chroot
#!/bin/sh

# 1. Download the keyring .deb manually from the Mint pool
# We use -c for continue and -O to specify the output path
wget -c http://packages.linuxmint.com/pool/main/l/linuxmint-keyring/linuxmint-keyring_2022.06.21_all.deb -O /tmp/linuxmint-keyring.deb

# 2. Install the keyring using dpkg (dpkg does not check GPG signatures)
dpkg -i /tmp/linuxmint-keyring.deb

# 3. Clean up the temporary file
rm -f /tmp/linuxmint-keyring.deb
cat << 'EOF' > /etc/apt/sources.list.d/mint.list 
deb http://packages.linuxmint.com gigi main upstream import backport
EOF
apt update
apt-get install -y mint-meta-cinnamon \
mint-artwork \
mint-themes \
mint-y-icons \
mint-x-icons \
mintupdate \
mintinstall \
mintwelcome \
mintlocale \
mintstick \
mintreport \
timeshift  \
live-installer
EOFMINT

mkdir -p config/hooks/normal 
chmod +x config/hooks/normal/010-mint-key.hook.chroot



mkdir -p config/hooks/live 
mkdir -p config/includes.chroot/lib/live/config

## we need to rerun broadcom dkms install with headers otherwise its not done!
cat <<EOF >config/hooks/normal/99999-broadcomdkms.hook.chroot
export imagever=`ls /usr/lib/modules | sort -rn | head -1`
apt-get install -y linux-headers-\${imagever}
dpkg-reconfigure broadcom-sta-dkms
update-initramfs -u -k \${imagever}
EOF
chmod 755 config/hooks/normal/99999-broadcomdkms.hook.chroot


cat <<'EOF' > config/hooks/live/999999-remove-old-kernels.hook.chroot
#!/bin/sh
set -e

KEEP=$(dpkg -l 'linux-image-*' | awk '/^ii/{print $2}' | sort -V | tail -1)

for KERNEL in $(dpkg -l 'linux-image-*' | awk '/^ii/{print $2}')
do
    [ "$KERNEL" = "$KEEP" ] && continue

    echo "Removing old kernel: $KERNEL"
    dpkg --purge "$KERNEL" || true
done
EOF

chmod 555 config/hooks/live/999999-remove-old-kernels.hook.chroot


cat <<EOF >config/hooks/live/99-enableflatpak.sh.hook.chroot
#!/bin/sh
flatpak remote-add --if-not-exists flathub https://flathub.org/repo/flathub.flatpakrepo
EOF
chmod +rx config/hooks/live/99*
# in Copenhagen tz
cat <<EOF >config/hooks/live/98-fixtz.sh.hook.chroot
#!/bin/sh
echo "Europe/Copenhagen" > /etc/timezone
ln -sf /usr/share/zoneinfo/Europe/Copenhagen /etc/localtime
EOF
chmod +rx config/hooks/live/98*

# get the make-persistence and make-bootstrap package
cat <<EOF >config/hooks/live/97-make-persistence.sh.hook.chroot
#!/bin/sh
dpkg -i /make-persistence.deb && rm /make-persistence.deb
dpkg -i /make-bootstrap.deb && rm /make-bootstrap.deb
EOF
chmod +rx config/hooks/live/97*

cat <<EOF >config/hooks/live/95-fix-cpfail-and-dirtyfrag.sh.hook.chroot
echo "install algif_aead /bin/false" > /etc/modprobe.d/disable-algif-aead.conf
rmmod algif_aead 2>/dev/null || true
sh -c "printf 'install esp4 /bin/false\ninstall esp6 /bin/false\ninstall rxrpc /bin/false\n' > /etc/modprobe.d/dirtyfrag.conf; rmmod esp4 esp6 rxrpc 2>/dev/null; echo 3 > /proc/sys/vm/drop_caches; true"
EOF
chmod +rx config/hooks/live/95*

lb config --initramfs live-boot
mkdir -p config/includes.chroot/usr/share/applications 
lb build
if [ -f "live-image-amd64.hybrid.iso" ]; then
	isoname=dabien-${desktop}-amd64-$(date "+%Y%m%d").iso
	mv live-image-amd64.hybrid.iso ${isoname}
	mv live-image-amd64.packages ${isoname}.packages.txt
	shasum ${isoname} binary/live/* >${isoname}.shasum
fi
exit 0

