
# Habilitar TLS 1.2
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Ignorar validacao SSL (somente laboratorio)
Add-Type @"
using System.Net;
using System.Security.Cryptography.X509Certificates;

public class TrustAllCertsPolicy : ICertificatePolicy
{
    public bool CheckValidationResult(
        ServicePoint srvPoint,
        X509Certificate certificate,
        WebRequest request,
        int certificateProblem)
    {
        return true;
    }
}
"@

[System.Net.ServicePointManager]::CertificatePolicy =
    New-Object TrustAllCertsPolicy

$MorpheusURL = " ***** < MORPHEUS URL >***** "
$Credential = Get-Credential

$Body = @{
    grant_type = "password"
    client_id  = "morph-api"
    username   = $Credential.UserName
    password   = $Credential.GetNetworkCredential().Password
}

$Response = Invoke-RestMethod `
    -Uri "$MorpheusURL/oauth/token" `
    -Method POST `
    -ContentType "application/x-www-form-urlencoded" `
    -Body $Body

$Token = $Response.access_token

if ($Token) {
    Write-Host "Token gerado com sucesso!" -ForegroundColor Green
    Write-Host $Token
} else {
    Write-Host "Token nao foi gerado!" -ForegroundColor Red
}

# ==========================================
# LISTAR TODOS OS GRUPOS DO MORPHEUS
# ==========================================

if (-not $Token) {
    throw "Token de autenticacao nao foi gerado."
}

# Configurar headers da API
$Headers = @{
    Authorization = "Bearer $Token"
    Accept        = "application/json"
}

try {

    Write-Host "`nConsultando grupos do Morpheus..." -ForegroundColor Cyan

    # Consultar todos os grupos
    $GroupsResponse = Invoke-RestMethod `
        -Uri "$MorpheusURL/api/groups" `
        -Method GET `
        -Headers $Headers `
        -ErrorAction Stop

    # Exibir resposta JSON completa
    Write-Host "`nResposta completa da API:" -ForegroundColor Yellow

    $GroupsResponse | ConvertTo-Json -Depth 20

    # Exibir somente ID e nome
    Write-Host "`nGrupos encontrados:" -ForegroundColor Green

    $GroupsResponse.groups |
        Format-Table id, name -AutoSize

}
catch {

    Write-Host "Erro ao consultar grupos:" -ForegroundColor Red
    Write-Host $_.Exception.Message

}

# ==========================================
# HPE MORPHEUS VM ESSENTIALS
# LISTAR USUARIOS E ROLES
# ==========================================

if (-not $Token) {
    throw "Token de autenticacao nao encontrado."
}

$Headers = @{
    Authorization = "Bearer $Token"
    Accept        = "application/json"
}

# ==========================================
# 1. LISTAR USUARIOS
# ==========================================

try {

    Write-Host "`n=== USUARIOS DO MORPHEUS ===" -ForegroundColor Cyan

    $UsersResponse = Invoke-RestMethod `
        -Uri "$MorpheusURL/api/users" `
        -Method GET `
        -Headers $Headers `
        -ErrorAction Stop

    $UsersResponse.users |
        Select-Object id, username, firstName, lastName, email |
        Format-Table -AutoSize

}
catch {
    Write-Host "Erro ao consultar usuarios: $($_.Exception.Message)" -ForegroundColor Red
}

# ==========================================
# 2. LISTAR ROLES
# ==========================================

try {

    Write-Host "`n=== ROLES DO MORPHEUS ===" -ForegroundColor Cyan

    $RolesResponse = Invoke-RestMethod `
        -Uri "$MorpheusURL/api/roles" `
        -Method GET `
        -Headers $Headers `
        -ErrorAction Stop

    $RolesResponse.roles |
        Select-Object id, authority, description |
        Format-Table -AutoSize

}
catch {
    Write-Host "Erro ao consultar roles: $($_.Exception.Message)" -ForegroundColor Red
}