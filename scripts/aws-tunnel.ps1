# Run on your LAPTOP (PowerShell) to open the AWS demo in your browser through an encrypted SSH tunnel.
#   .\scripts\aws-tunnel.ps1 -Ip <EC2 public IPv4> [-Key $HOME\.ssh\hrc-key.pem]
# Stop the local Docker stack first: it uses the same ports (3000, 8080, 8180).
param(
  [Parameter(Mandatory = $true)][string]$Ip,
  [string]$Key = "$HOME\.ssh\hrc-key.pem"
)
ssh -i $Key `
  -L 8444:localhost:8444 -L 3000:localhost:3000 -L 8180:localhost:8180 -L 8080:localhost:8080 `
  -o ServerAliveInterval=30 `
  "ubuntu@$Ip" "bash ~/hrc-deploy/scripts/aws-port-forward.sh"
