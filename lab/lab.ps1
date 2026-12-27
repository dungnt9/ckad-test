# CKAD practice lab. Usage: .\lab start 6 | score [question] | reset | shell | list | stop | delete
param([string]$Command = 'help', [string]$Arg = '')
$root = Split-Path $PSScriptRoot
$kubeconfig = Join-Path $root '.state\kubeconfig-host'
$compose = @('compose', '-f', (Join-Path $root 'lab\compose.yaml'))
$node = 'ckad-control-plane'
$metrics = 'https://github.com/kubernetes-sigs/metrics-server/releases/download/v0.8.0/components.yaml'

function Assert-Ok($what) { if ($LASTEXITCODE -ne 0) { Write-Host "FAILED: $what" -ForegroundColor Red; exit 1 } }

function Start-Lab {
    docker info --format '{{.ServerVersion}}' | Out-Null
    Assert-Ok 'Docker is not running - open Docker Desktop first'
    foreach ($d in '.state', 'workspace', 'results') { New-Item -ItemType Directory -Force (Join-Path $root $d) | Out-Null }
    if (-not (docker ps -aq --filter "name=^$node$")) {
        # Own kubeconfig file: the current context in ~/.kube/config is left alone
        kind create cluster --config (Join-Path $root 'lab\kind.yaml') --kubeconfig $kubeconfig --wait 180s
        Assert-Ok 'create cluster'
        kubectl --kubeconfig $kubeconfig apply -f $metrics
        Assert-Ok 'install metrics-server'
        kubectl --kubeconfig $kubeconfig -n kube-system patch deployment metrics-server --type=json --patch-file (Join-Path $root 'lab\metrics-patch.json')
        Assert-Ok 'patch metrics-server'
    } else {
        docker start $node | Out-Null
        Assert-Ok 'start cluster'
    }
    $internal = (kind get kubeconfig --name ckad --internal) -join "`n"
    Assert-Ok 'read kubeconfig'
    [IO.File]::WriteAllText((Join-Path $root '.state\kubeconfig'), $internal + "`n")
    docker @compose up -d   # builds only when the image is missing
    Assert-Ok 'start the lab container'
}

switch ($Command) {
    'start' {
        if ($Arg -notmatch '^\d+$') { Write-Host 'Usage: .\lab start <1-20>   (start with 6)'; exit 1 }
        Start-Lab
        docker exec ckad-lab labctl start $Arg
        Assert-Ok "start exam $Arg"
        Write-Host "`nReady: http://localhost:9090" -ForegroundColor Green
        if (-not $env:CKAD_NO_BROWSER) { Start-Process 'http://localhost:9090' }
    }
    'score'  { docker exec ckad-lab labctl score $Arg }
    'reset'  { docker exec ckad-lab labctl reset }
    'list'   { docker exec ckad-lab labctl list }
    'shell'  { docker exec -it ckad-lab bash }
    'stop'   { docker @compose stop; docker stop $node }
    'delete' { docker @compose down -v --rmi all; kind delete cluster --name ckad --kubeconfig $kubeconfig }
    default  { Write-Host 'Usage: .\lab start <1-20> | score [question] | reset | shell | list | stop | delete' }
}
exit $LASTEXITCODE
