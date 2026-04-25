param(
    [string]$ApiKey = $env:LLM_API_KEY,
    [string]$BaseUrl = $env:LLM_BASE_URL,
    [string]$Endpoint = $env:LLM_ENDPOINT,
    [string]$Model = $env:LLM_MODEL,
    [string]$SystemPrompt = $env:LLM_SYSTEM_PROMPT,
    [string]$UserPrompt = $env:LLM_USER_PROMPT
)

function Import-DotEnv {
    param(
        [string[]]$Candidates
    )

    foreach ($PathItem in $Candidates) {
        if (-not (Test-Path -LiteralPath $PathItem)) {
            continue
        }

        Get-Content -LiteralPath $PathItem | ForEach-Object {
            $Line = $_.Trim()
            if (-not $Line -or $Line.StartsWith("#") -or -not $Line.Contains("=")) {
                return
            }

            $Parts = $Line.Split("=", 2)
            $Name = $Parts[0].Trim()
            $Value = $Parts[1].Trim()

            if (-not $Name -or [Environment]::GetEnvironmentVariable($Name, "Process")) {
                return
            }

            if ($Value.Length -ge 2) {
                $FirstChar = $Value.Substring(0, 1)
                $LastChar = $Value.Substring($Value.Length - 1, 1)
                if (($FirstChar -eq '"' -and $LastChar -eq '"') -or ($FirstChar -eq "'" -and $LastChar -eq "'")) {
                    $Value = $Value.Substring(1, $Value.Length - 2)
                }
            }

            [Environment]::SetEnvironmentVariable($Name, $Value, "Process")
        }

        break
    }
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Import-DotEnv -Candidates @(
    (Join-Path (Get-Location) ".env"),
    (Join-Path $ScriptDir ".env"),
    (Join-Path (Split-Path -Parent $ScriptDir) ".env")
)

if (-not $ApiKey) { $ApiKey = $env:LLM_API_KEY }
if (-not $BaseUrl) { $BaseUrl = $env:LLM_BASE_URL }
if (-not $Endpoint) { $Endpoint = $env:LLM_ENDPOINT }
if (-not $Model) { $Model = $env:LLM_MODEL }
if (-not $SystemPrompt) { $SystemPrompt = $env:LLM_SYSTEM_PROMPT }
if (-not $UserPrompt) { $UserPrompt = $env:LLM_USER_PROMPT }

if (-not $ApiKey) { throw "Missing LLM_API_KEY" }
if (-not $BaseUrl) { throw "Missing LLM_BASE_URL" }
if (-not $Model) { throw "Missing LLM_MODEL" }
if (-not $Endpoint) { $Endpoint = "/chat/completions" }
if (-not $SystemPrompt) { $SystemPrompt = "You are a helpful assistant." }
if (-not $UserPrompt) { $UserPrompt = "请用三句话介绍 chat completions。" }

$Url = $BaseUrl.TrimEnd("/") + "/" + $Endpoint.TrimStart("/")
$Headers = @{
    Authorization = "Bearer $ApiKey"
    "Content-Type" = "application/json"
}

$BodyObject = @{
    model = $Model
    messages = @(
        @{
            role = "system"
            content = $SystemPrompt
        },
        @{
            role = "user"
            content = $UserPrompt
        }
    )
    temperature = 0.2
    stream = $false
}

$Body = $BodyObject | ConvertTo-Json -Depth 6

try {
    $Response = Invoke-RestMethod -Method Post -Uri $Url -Headers $Headers -Body $Body -TimeoutSec 60
    Write-Host "=== Request URL ==="
    Write-Host $Url
    Write-Host ""
    Write-Host "=== Model Reply ==="

    if ($Response.choices[0].message.content) {
        $Response.choices[0].message.content
    } else {
        $Response | ConvertTo-Json -Depth 8
    }
} catch {
    Write-Error $_
    exit 1
}
