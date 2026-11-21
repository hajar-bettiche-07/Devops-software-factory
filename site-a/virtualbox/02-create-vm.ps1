# Site A : cree une VM Ubuntu Server dans VirtualBox
# Usage : powershell -ExecutionPolicy Bypass -File .\02-create-vm.ps1 -Name gitea -RamMB 2048 -Cpus 2 -DiskGB 20
param(
    [string]$Name   = "ansible-control",
    [int]   $RamMB  = 4096,
    [int]   $Cpus   = 2,
    [int]   $DiskGB = 25
)

$VBox     = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$ISO      = "$env:USERPROFILE\Downloads\ubuntu-24.04.4-live-server-amd64.iso"
$HostOnly = "VirtualBox Host-Only Ethernet Adapter #2"   # reseau 192.168.60.0/24
$Disk     = "$env:USERPROFILE\VirtualBox VMs\$Name\$Name.vdi"

# 1. Creer et enregistrer la VM
& $VBox createvm --name $Name --ostype Ubuntu_64 --register

# 2. RAM, CPU, carte graphique
& $VBox modifyvm $Name --memory $RamMB --cpus $Cpus --ioapic on --graphicscontroller vmsvga --vram 16

# 3. Carte 1 = NAT (acces Internet), Carte 2 = reseau prive du site A
& $VBox modifyvm $Name --nic1 nat
& $VBox modifyvm $Name --nic2 hostonly --hostonlyadapter2 $HostOnly

# 4. Disque dynamique (ne prend que la place utilisee)
& $VBox createmedium disk --filename $Disk --size ($DiskGB * 1024) --format VDI
& $VBox storagectl $Name --name "SATA" --add sata --controller IntelAhci
& $VBox storageattach $Name --storagectl "SATA" --port 0 --device 0 --type hdd --medium $Disk

# 5. ISO d'installation, demarrage sur le DVD puis sur le disque
& $VBox storageattach $Name --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium $ISO
& $VBox modifyvm $Name --boot1 dvd --boot2 disk --boot3 none --boot4 none

Write-Host "VM $Name creee ($RamMB Mo RAM, $Cpus CPU, $DiskGB Go disque)"