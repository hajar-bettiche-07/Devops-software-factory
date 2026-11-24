# Site B : cree la VM Proxmox VE dans VirtualBox (virtualisation imbriquee)
# Usage : powershell -ExecutionPolicy Bypass -File .\04-create-proxmox-vm.ps1
param(
    [string]$Name   = "proxmox",
    [int]$RamMB     = 12288,
    [int]$Cpus      = 6,
    [int]$DiskGB    = 120
)

$VBox     = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$HostOnly = "VirtualBox Host-Only Ethernet Adapter"   # reseau du site B : 192.168.56.0/24
$Disk     = "$env:USERPROFILE\VirtualBox VMs\$Name\$Name.vdi"

# Lance VBoxManage et ARRETE le script a la premiere erreur
function Invoke-VBox {
    & $VBox @args
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERREUR : VBoxManage $args" -ForegroundColor Red
        exit 1
    }
}

# 0. Trouver l'ISO Proxmox la plus recente dans Telechargements
$Iso = Get-ChildItem "$env:USERPROFILE\Downloads\proxmox-ve_*.iso" -ErrorAction SilentlyContinue |
       Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $Iso) { Write-Host "ISO Proxmox introuvable dans Telechargements" -ForegroundColor Red; exit 1 }
Write-Host "ISO utilisee : $($Iso.Name)"

# 1. Reseau du site B : 192.168.56.1, sans DHCP (Proxmox a une IP fixe)
Invoke-VBox hostonlyif ipconfig $HostOnly --ip 192.168.56.1 --netmask 255.255.255.0

# 2. Creer la VM : RAM, CPU, VIRTUALISATION IMBRIQUEE (indispensable pour Proxmox)
Invoke-VBox createvm --name $Name --ostype Debian_64 --register
Invoke-VBox modifyvm $Name --memory $RamMB --cpus $Cpus --ioapic on --nested-hw-virt on --graphicscontroller vmsvga --vram 32

# 3. Reseau : carte 1 = site B (mode promiscuite pour les VM de Proxmox), carte 2 = NAT (Internet)
Invoke-VBox modifyvm $Name --nic1 hostonly --hostonlyadapter1 $HostOnly --nicpromisc1 allow-all
Invoke-VBox modifyvm $Name --nic2 nat

# 4. Disque de 120 Go (dynamique : il ne prend que la place utilisee)
Invoke-VBox createmedium disk --filename $Disk --size ($DiskGB * 1024) --format VDI
Invoke-VBox storagectl $Name --name "SATA" --add sata --controller IntelAhci
Invoke-VBox storageattach $Name --storagectl "SATA" --port 0 --device 0 --type hdd --medium $Disk

# 5. ISO d'installation, demarrage sur le DVD puis le disque
Invoke-VBox storageattach $Name --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium $Iso.FullName
Invoke-VBox modifyvm $Name --boot1 dvd --boot2 disk --boot3 none --boot4 none

# 6. Demarrage AVEC fenetre (l'installateur Proxmox est graphique)
Invoke-VBox startvm $Name --type gui
Write-Host "VM $Name demarree : suivre l'installateur Proxmox dans la fenetre." -ForegroundColor Green