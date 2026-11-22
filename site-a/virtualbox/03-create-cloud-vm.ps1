# Site A : cree une VM a partir de l'image cloud Ubuntu 24.04 + seed cloud-init
# Usage : powershell -ExecutionPolicy Bypass -File .\03-create-cloud-vm.ps1 -Name gitea-01
param(
    [Parameter(Mandatory = $true)][string]$Name,
    [int]$RamMB  = 2048,
    [int]$Cpus   = 2,
    [int]$DiskGB = 20
)

$VBox     = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$Image    = "$env:USERPROFILE\Downloads\noble-server-cloudimg-amd64.vmdk"
$Seed     = "$env:USERPROFILE\Downloads\seed-$Name.iso"
$HostOnly = "VirtualBox Host-Only Ethernet Adapter #2"   # reseau 192.168.60.0/24
$Disk     = "$env:USERPROFILE\VirtualBox VMs\$Name\$Name.vdi"

# Lance VBoxManage et ARRETE le script a la premiere erreur
function Invoke-VBox {
    & $VBox @args
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERREUR : VBoxManage $args" -ForegroundColor Red
        exit 1
    }
}

# 0. Verifications avant de commencer
if (-not (Test-Path $Image)) { Write-Host "Image cloud introuvable : $Image" -ForegroundColor Red; exit 1 }
if (-not (Test-Path $Seed))  { Write-Host "Seed introuvable : $Seed" -ForegroundColor Red; exit 1 }

# 1. Creer et enregistrer la VM
Invoke-VBox createvm --name $Name --ostype Ubuntu_64 --register
Invoke-VBox modifyvm $Name --memory $RamMB --cpus $Cpus --ioapic on --graphicscontroller vmsvga --vram 16

# 2. Reseau : carte 1 NAT (Internet), carte 2 reseau prive du site A
Invoke-VBox modifyvm $Name --nic1 nat --nic2 hostonly --hostonlyadapter2 $HostOnly

# 3. Port serie : les images cloud Ubuntu l'attendent pour demarrer correctement
Invoke-VBox modifyvm $Name --uart1 0x3F8 4 --uartmode1 disconnected

# 4. Disque : copie de l'image cloud (un disque par VM) puis agrandissement.
#    L'image est retiree du registre VirtualBox avant et apres la copie :
#    son UUID vide provoque une erreur des la 2e copie sinon.
& $VBox closemedium disk $Image 2>&1 | Out-Null
Invoke-VBox clonemedium disk $Image $Disk --format VDI
& $VBox closemedium disk $Image 2>&1 | Out-Null
Invoke-VBox modifymedium disk $Disk --resize ($DiskGB * 1024)
Invoke-VBox storagectl $Name --name "SATA" --add sata --controller IntelAhci
Invoke-VBox storageattach $Name --storagectl "SATA" --port 0 --device 0 --type hdd --medium $Disk

# 5. Seed cloud-init (lu au premier demarrage)
Invoke-VBox storageattach $Name --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium $Seed
Invoke-VBox modifyvm $Name --boot1 disk --boot2 none --boot3 none --boot4 none

# 6. Demarrage sans fenetre (comme un vrai serveur)
Invoke-VBox startvm $Name --type headless
Write-Host "VM $Name demarree. cloud-init la configure (1 a 2 minutes)." -ForegroundColor Green
