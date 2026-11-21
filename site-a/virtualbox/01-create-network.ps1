# Site A (PC d'Amina) : reseau prive hote 192.168.60.0/24, sans DHCP
# Usage : powershell -ExecutionPolicy Bypass -File .\01-create-network.ps1
$VBox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"

# 1. Creer une nouvelle carte reseau privee hote
$out  = & $VBox hostonlyif create
$name = ($out | Select-String "Interface '(.+)' was").Matches.Groups[1].Value

# 2. Lui donner l'adresse 192.168.60.1/24
& $VBox hostonlyif ipconfig $name --ip 192.168.60.1 --netmask 255.255.255.0

Write-Host "Reseau cree : $name (192.168.60.1/24)"