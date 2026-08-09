#!/usr/bin/env bash

def_cores=$1
def_ram=$2
def_vram=$3
def_disk=$4

usage() {
  cat <<EOF

Usage:
  my-vm-launcher NAME
  my-vm-launcher --add ISO NAME USER [CORES:${def_cores}] [RAM:${def_ram}G] [VRAM:${def_vram}G] [DISK:${def_disk}G]
EOF
  exit 1
}

if [[ -z "$5" ]]; then
  usage
fi

vm=$5

add=0
if [[ $vm = "--add" ]]; then
  add=1
elif ! [[ -d "$vm" ]]; then
  echo "No VM ${vm} found!"
  usage
else
  sed -i -zE 's/[ \t]*-drive\s+media\b[^\n\\]*\\?\n*//' "${vm}/${vm}-patched.sh"
  ${vm}/${vm}-patched.sh
  exit 0
fi
if ! [[ $add -eq 1 ]]; then
  exit 1
fi

iso=$6
vm=$7
user=$8
cores=${9:-${def_cores}}
ram=${10:-${def_ram}}
vram=${11:-${def_vram}}
disk=${12:-${def_disk}}

if ! quickget --create-config "$vm" "$iso"; then
  exit 1
fi

cat <<EOF >> "${vm}.conf"
cpu_cores="$cores"
ram="${ram}G"
disk_size="${disk}G"
EOF

quickemu --vm "${vm}.conf"

echo "#!/usr/bin/env bash" > "${vm}/${vm}-patched.sh"
echo export LD_LIBRARY_PATH="$(nix eval --raw nixpkgs#vulkan-loader)/lib" >> "${vm}/${vm}-patched.sh"

add_fs=0
if ! [[ -z "$user" ]]; then
    add_fs=1
    cat <<EOF >> "${vm}/${vm}-patched.sh"
virtiofsd \\
 --socket-path=${vm}/${vm}-fs.socket \\
 --shared-dir=../attic/${user} \\
 --cache=auto \\
 --translate-uid=map:1000:1000:1 \\
 --translate-gid=map:1000:100:1 &
EOF
    userexists=0
    if ! mkdir -p "../attic/${user}"; then
        userexists=1
    fi
    cat <<EOF > "../attic/${user}/install_virtiofs.sh"
#!/bin/bash
cd /home
mv ${user} ${user}.bak
$(if [[ $userexists -eq 0 ]]; then echo "rsync -a --info=progress2 ${user}.bak/ hostdir"; fi)
sudo echo hostdir /home/${user} virtiofs defaults,nofail 0 0 >> /etc/fstab
EOF
    chmod a+x "../attic/${user}/install_virtiofs.sh"
fi

USE_FS="$add_fs" FS_SOCK="${vm}/${vm}-fs.socket" RAM="$ram" VRAM="$vram" perl -0777 -pe '
BEGIN {
    $memobj = "-object memory-backend-memfd,id=mem,size=$ENV{RAM}G,share=on ";
    $scsi = "    -object iothread,id=iothread0 \\
    -device virtio-scsi-pci,id=scsi0,iothread=iothread0,num_queues=8 \\
    -device scsi-hd,drive=SystemDisk,rotation_rate=1 \\\n";
    $virtiofs = "    -chardev socket,id=virtiofs,path=$ENV{FS_SOCK} \\
    -device vhost-user-fs-pci,chardev=virtiofs,tag=hostdir \\\n";
}

# Canonicalize the memory-backend object (if present)
$have_memobj =
    s{
        -object
        \s+
        memory-backend-memfd
        [^\n\\]*
    }{$memobj}xeg;

# Remove virtio-balloon
s{
    [ \t]*-device\s+virtio-balloon\b[^\n\\]*(?:\\)?
    \n?
}{}xg;

# Remove virtio-blk-pci
s{
    [ \t]*-device\s+virtio-blk-pci\b[^\n\\]*(?:\\)?
    \n?
}{}xg;

# Remove fsdev
s{
    [ \t]*-fsdev\s+local\b[^\n\\]*(?:\\)?
    \n?
}{}xg;

# Remove virtio-9p-pci and replace with virtio-scsi-pci + optional virtiofs
s{
    [ \t]*-device\s+virtio-9p-pci\b[^\n\\]*(?:\\)?
    \n?
}{$scsi . ($ENV{USE_FS} ? $virtiofs : "")}xeg;

# Canonicalize virtio-vga-gl
s{
    -device\s+virtio-vga-gl\b[^\n\\]*
}{
    "-device virtio-vga-gl,hostmem=$ENV{VRAM}G,blob=on,venus=on "
}xeg;

# Canonicalize virtio-net-pci
s{
    -device\s+virtio-net-pci\b[^\n\\]*
}{
    "-device virtio-net-pci,netdev=nic,mq=on,vectors=10 "
}xeg;

# Remove smb=... from user netdev
s{
    (-netdev\s+user\b[^\\\n]*?)
    ,smb=[^,\\\n]*
}{$1}xg;

# Replace cache=... from drive
s{
    (-drive\s+id\b[^\\\n]*?)
    ,cache=[^,\\\n]*
}{$1,cache=none}xg;

# Replace aio=... from drive
s{
    (-drive\s+id\b[^\\\n]*?)
    ,aio=[^,\\\n]*
}{$1,aio=native}xg;

# Canonicalize -machine
s{
    (-machine\s+q35\b[^\\\n]*)
}{
    my $m = $1;

    if ($m =~ /memory-backend=/) {
        $m =~ s/memory-backend=[^,\\ ]*/memory-backend=mem/;
    } else {
        $m =~ s/accel=kvm\b/accel=kvm,memory-backend=mem/;
    }

    if (!$have_memobj) {
        $m .= "\\\n    $memobj";
        $have_memobj = 1;
    }

    $m;
}xeg;
' "${vm}/${vm}.sh" >> "${vm}/${vm}-patched.sh"
chmod a+x "${vm}/${vm}-patched.sh"

cat <<EOF
Run in guest:
    mkdir /home/hostdir
    mount -t virtiofs hostdir /home/hostdir
    /home/hostdir/install_virtiofs.sh
EOF
