# Windows client: .\gen_traffic.ps1 -Target 192.168.56.101 -Minutes 15
param([string]$Target="192.168.56.101",[int]$Minutes=15)
$end=(Get-Date).AddMinutes($Minutes)
while((Get-Date) -lt $end){
  curl.exe -s  -o NUL "http://$Target/"
  curl.exe -sk -o NUL "https://$Target/"
  curl.exe -s  -o NUL -u student:password123 "http://$Target/"
  nslookup lab.local $Target | Out-Null
  ssh -o BatchMode=yes -o StrictHostKeyChecking=no -o ConnectTimeout=3 "kali@$Target" true 2>$null
  Start-Sleep -Seconds (Get-Random -Minimum 2 -Maximum 6)
}
