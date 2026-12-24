# AVISO: uso ACADEMICO, em ambiente controlado (VM de laboratorio ou sistema autorizado por escrito). Veja AVISO.md na raiz.
<#
.SYNOPSIS  Criptografa / descriptografa um arquivo (AES-256-CBC + HMAC-SHA256, chave derivada da senha com PBKDF2).
           Uso defensivo: proteger evidências e relatórios antes de guardar ou enviar.
.USO       .\Cripto-Arquivo.ps1 -Modo Cifrar   -Arquivo evidencia.zip        # gera evidencia.zip.enc
           .\Cripto-Arquivo.ps1 -Modo Decifrar -Arquivo evidencia.zip.enc    # gera evidencia.zip
.NOTAS     - A senha é pedida no terminal (não fica no histórico). GUARDE-A em cofre: sem ela não há recuperação.
           - Envie a senha por canal DIFERENTE do arquivo.
           - O HMAC detecta senha errada ou arquivo adulterado (o arquivo não é descriptografado nesses casos).
           - Lê o arquivo inteiro na memória: indicado para evidências de até algumas centenas de MB.
           - Requer .NET Framework 4.7.2+ ou PowerShell 7 (Windows 10/Server 2016 atualizados já têm).
           - Formato próprio deste kit (não é compatível com openssl). Para formato padrão: 7-Zip com AES-256 ou GPG.
#>
param(
    [Parameter(Mandatory)][ValidateSet('Cifrar', 'Decifrar')][string]$Modo,
    [Parameter(Mandatory)][string]$Arquivo
)
$ErrorActionPreference = 'Stop'
if (-not (Test-Path $Arquivo -PathType Leaf)) { throw "Arquivo não existe: $Arquivo" }
$Arquivo = (Resolve-Path $Arquivo).Path        # caminho completo (o .NET não usa a pasta atual do PowerShell)
$Iter = 200000
$Magic = [Text.Encoding]::ASCII.GetBytes('SOC1')

function Ler-Senha([string]$msg) {
    $s = Read-Host $msg -AsSecureString
    $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)
    try { [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b) } finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) }
}
function Derivar([string]$senha, [byte[]]$salt) {
    $kdf = New-Object Security.Cryptography.Rfc2898DeriveBytes($senha, $salt, $Iter, [Security.Cryptography.HashAlgorithmName]::SHA256)
    try { $kdf.GetBytes(64) } finally { $kdf.Dispose() }     # 32 bytes de cifra + 32 bytes de HMAC
}
function Iguais([byte[]]$a, [byte[]]$b) {                       # comparação em tempo constante
    if ($a.Length -ne $b.Length) { return $false }
    $d = 0; for ($i = 0; $i -lt $a.Length; $i++) { $d = $d -bor ($a[$i] -bxor $b[$i]) }
    return ($d -eq 0)
}
function Juntar([byte[][]]$partes) {
    $ms = New-Object IO.MemoryStream; foreach ($p in $partes) { $ms.Write($p, 0, $p.Length) }; $ms.ToArray()
}

$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
if ($Modo -eq 'Cifrar') {
    $saida = "$Arquivo.enc"; if (Test-Path $saida) { throw "Já existe $saida" }
    $s1 = Ler-Senha 'Senha'; $s2 = Ler-Senha 'Repita a senha'
    if ($s1 -ne $s2) { throw 'As senhas não conferem.' }
    $salt = New-Object byte[] 16; $iv = New-Object byte[] 16; $rng.GetBytes($salt); $rng.GetBytes($iv)
    $chaves = Derivar $s1 $salt; $kEnc = $chaves[0..31]; $kMac = $chaves[32..63]
    $aes = [Security.Cryptography.Aes]::Create(); $aes.KeySize = 256; $aes.Mode = 'CBC'; $aes.Padding = 'PKCS7'; $aes.Key = [byte[]]$kEnc; $aes.IV = $iv
    $claro = [IO.File]::ReadAllBytes($Arquivo)
    $cifrado = $aes.CreateEncryptor().TransformFinalBlock($claro, 0, $claro.Length)
    $corpo = Juntar @($Magic, $salt, $iv, $cifrado)
    $hmac = (New-Object Security.Cryptography.HMACSHA256(, [byte[]]$kMac)).ComputeHash($corpo)
    [IO.File]::WriteAllBytes($saida, (Juntar @($corpo, $hmac)))
    Write-Host "Criado: $saida"; (Get-FileHash $saida -Algorithm SHA256) | Format-List Hash
}
else {
    $dados = [IO.File]::ReadAllBytes($Arquivo)
    if ($dados.Length -lt 4 + 16 + 16 + 16 + 32 -or [Text.Encoding]::ASCII.GetString($dados, 0, 4) -ne 'SOC1') { throw 'Arquivo não está no formato deste script.' }
    $saida = if ($Arquivo -like '*.enc') { $Arquivo.Substring(0, $Arquivo.Length - 4) } else { "$Arquivo.dec" }
    if (Test-Path $saida) { throw "Já existe $saida" }
    $salt = $dados[4..19]; $iv = [byte[]]$dados[20..35]
    $corpoLen = $dados.Length - 32
    $corpo = [byte[]]$dados[0..($corpoLen - 1)]; $hmacLido = [byte[]]$dados[$corpoLen..($dados.Length - 1)]
    $chaves = Derivar (Ler-Senha 'Senha') ([byte[]]$salt); $kEnc = $chaves[0..31]; $kMac = $chaves[32..63]
    $hmac = (New-Object Security.Cryptography.HMACSHA256(, [byte[]]$kMac)).ComputeHash($corpo)
    if (-not (Iguais $hmac $hmacLido)) { throw 'Senha errada ou arquivo alterado/corrompido.' }
    $aes = [Security.Cryptography.Aes]::Create(); $aes.KeySize = 256; $aes.Mode = 'CBC'; $aes.Padding = 'PKCS7'; $aes.Key = [byte[]]$kEnc; $aes.IV = $iv
    $cif = [byte[]]$dados[36..($corpoLen - 1)]
    $claro = $aes.CreateDecryptor().TransformFinalBlock($cif, 0, $cif.Length)
    [IO.File]::WriteAllBytes($saida, $claro)
    Write-Host "Criado: $saida"
}
