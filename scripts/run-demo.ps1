param(
    [ValidateRange(1024, 65535)][int]$ApiPort = 8080,
    [ValidateRange(1024, 65535)][int]$DbPort = 13306,
    [switch]$DatabaseOnly
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

function Find-Java17 {
    $candidates = @()
    if ($env:JAVA_HOME) { $candidates += (Join-Path $env:JAVA_HOME 'bin/java.exe') }
    $javaOnPath = Get-Command java.exe -ErrorAction SilentlyContinue
    if ($javaOnPath) { $candidates += $javaOnPath.Source }
    $userJdks = Join-Path ([Environment]::GetFolderPath('UserProfile')) '.jdks'
    foreach ($jdkRoot in @($userJdks, (Join-Path $env:ProgramFiles 'Java'))) {
        if (Test-Path -LiteralPath $jdkRoot) {
            $candidates += @(Get-ChildItem -Directory -LiteralPath $jdkRoot | ForEach-Object {
                Join-Path $_.FullName 'bin/java.exe'
            })
        }
    }
    foreach ($candidate in $candidates) {
        if (-not (Test-Path -LiteralPath $candidate -PathType Leaf)) { continue }
        $versionLine = & $candidate --version | Select-Object -First 1
        if ($versionLine -match '^(?:openjdk|java) (\d+)' -and [int]$Matches[1] -ge 17) { return $candidate }
    }
    throw 'Java 17 or newer is required. Set JAVA_HOME to its installation directory.'
}

function Assert-FreePort([int]$Port) {
    $listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, $Port)
    try { $listener.Start() } catch { throw "Local TCP port $Port is already in use." } finally { $listener.Stop() }
}

function Invoke-LocalMysql([string]$Sql, [string]$Password) {
    $ErrorActionPreference = 'Continue'
    $previousMysqlPassword = $env:MYSQL_PWD
    try {
        $env:MYSQL_PWD = $Password
        $Sql | & $mysqlClient --no-defaults --protocol=TCP --host=127.0.0.1 "--port=$DbPort" --user=root --batch --skip-column-names 2>$null | Out-Null
        return $LASTEXITCODE
    } finally {
        $env:MYSQL_PWD = $previousMysqlPassword
    }
}

$project = Split-Path -Parent $PSScriptRoot
$mysqlServer = (Get-Command mysqld.exe -ErrorAction Stop).Source
$mysqlBin = Split-Path -Parent $mysqlServer
$mysqlBase = Split-Path -Parent $mysqlBin
$mysqlClient = Join-Path $mysqlBin 'mysql.exe'
$mysqlAdmin = Join-Path $mysqlBin 'mysqladmin.exe'
if (-not $DatabaseOnly) {
    $java = Find-Java17
    $jar = Join-Path $project 'target/pet-growth-backend-1.0.0.jar'
    if (-not (Test-Path -LiteralPath $jar -PathType Leaf)) {
        $jar = Join-Path $project 'pet-growth-backend.jar'
    }
    if (-not (Test-Path -LiteralPath $jar -PathType Leaf)) { throw 'Build the executable JAR with mvn clean package first.' }
    if ($ApiPort -eq $DbPort) { throw 'API and database ports must differ.' }
    Assert-FreePort $ApiPort
}
Assert-FreePort $DbPort

$mysqlProcess = $null
Push-Location -LiteralPath $project
try {
    New-Item -ItemType Directory -Path 'data' -Force | Out-Null
    if (-not (Test-Path -LiteralPath 'data/demo-credentials.json')) {
        $credentials = [ordered]@{
            dbPassword = [Guid]::NewGuid().ToString('N')
            rootPassword = [Guid]::NewGuid().ToString('N')
            jwtSecret = [Guid]::NewGuid().ToString('N') + [Guid]::NewGuid().ToString('N')
        }
        $credentials | ConvertTo-Json | Set-Content -LiteralPath 'data/demo-credentials.json' -Encoding UTF8
    }
    $credentials = Get-Content -LiteralPath 'data/demo-credentials.json' -Raw | ConvertFrom-Json

    if (-not (Test-Path -LiteralPath 'data/mysql/mysql')) {
        Write-Host 'Initializing the project-local MySQL data directory...'
        & $mysqlServer --no-defaults "--basedir=$mysqlBase" --datadir=./data/mysql --log-error=initialize.err --initialize-insecure
        if ($LASTEXITCODE -ne 0) { throw 'MySQL initialization failed. Check data/mysql/initialize.err.' }
    }

    $mysqlArguments = @('--no-defaults', ('--basedir="' + $mysqlBase + '"'), '--datadir=./data/mysql',
        "--port=$DbPort", '--bind-address=127.0.0.1', '--mysqlx=OFF', '--log-error=mysqld.err', '--pid-file=mysqld.pid')
    $mysqlProcess = Start-Process -FilePath $mysqlServer -ArgumentList $mysqlArguments -WorkingDirectory $project -PassThru -WindowStyle Hidden

    $rootPassword = $credentials.rootPassword
    $bootstrapped = Test-Path -LiteralPath 'data/mysql-ready'
    $isReady = $false
    for ($trial = 0; $trial -lt 45; $trial++) {
        if ($mysqlProcess.HasExited) { throw 'MySQL stopped during startup. Check data/mysql/mysqld.err.' }
        $validRoot = (Invoke-LocalMysql 'SELECT 1;' $rootPassword) -eq 0
        if ($validRoot) { $isReady = $true; break }
        if (-not $bootstrapped -and (Invoke-LocalMysql 'SELECT 1;' '') -eq 0) {
            $isReady = $true
            $rootPassword = ''
            break
        }
        Start-Sleep -Seconds 1
    }
    if (-not $isReady) { throw 'MySQL did not become ready within 45 seconds. Check data/mysql/mysqld.err.' }

    if (-not $bootstrapped) {
        $bootstrapSql = @"
CREATE DATABASE IF NOT EXISTS pet_growth CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
CREATE USER IF NOT EXISTS 'pet_growth'@'127.0.0.1' IDENTIFIED BY '$($credentials.dbPassword)';
ALTER USER 'pet_growth'@'127.0.0.1' IDENTIFIED BY '$($credentials.dbPassword)';
GRANT ALL PRIVILEGES ON pet_growth.* TO 'pet_growth'@'127.0.0.1';
ALTER USER 'root'@'localhost' IDENTIFIED BY '$($credentials.rootPassword)';
"@
        if ((Invoke-LocalMysql $bootstrapSql $rootPassword) -ne 0) {
            throw 'Creating the local database or database user failed.'
        }
        New-Item -ItemType File -Path 'data/mysql-ready' -Force | Out-Null
    }

    if ($DatabaseOnly) {
        Write-Host "MySQL is ready at 127.0.0.1:$DbPort. Read data/demo-credentials.json for local settings."
        Read-Host 'Press Enter to stop MySQL after closing the API' | Out-Null
        return
    }

    $env:DB_URL = "jdbc:mysql://127.0.0.1:$DbPort/pet_growth?characterEncoding=UTF-8&connectionTimeZone=LOCAL&sslMode=DISABLED&allowPublicKeyRetrieval=true"
    $env:DB_USER = 'pet_growth'
    $env:DB_PASSWORD = $credentials.dbPassword
    $env:JWT_SECRET = $credentials.jwtSecret
    $env:PORT = [string]$ApiPort
    $env:SERVER_ADDRESS = '127.0.0.1'
    $env:STORAGE_ROOT = './data/uploads'

    Write-Host "Starting API at http://127.0.0.1:$ApiPort (Ctrl+C to stop)."
    & $java '-Dfile.encoding=UTF-8' -jar $jar '--spring.profiles.active=demo'
    if ($LASTEXITCODE -ne 0) { throw "Java exited with code $LASTEXITCODE." }
} finally {
    if ($mysqlProcess -and -not $mysqlProcess.HasExited) {
        $previousMysqlPassword = $env:MYSQL_PWD
        try {
            $env:MYSQL_PWD = $credentials.rootPassword
            & $mysqlAdmin --no-defaults --protocol=TCP --host=127.0.0.1 "--port=$DbPort" --user=root shutdown 2>$null
            if (-not $mysqlProcess.WaitForExit(6000)) { Stop-Process -Id $mysqlProcess.Id }
        } finally { $env:MYSQL_PWD = $previousMysqlPassword }
    }
    Pop-Location
}
