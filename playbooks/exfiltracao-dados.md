# Playbook – Exfiltração de dados (dados saindo da rede)

**Sinal típico:** muito tráfego de saída, arquivo compactado grande, envio para IP/porta incomum, uso de nuvem pessoal.

## Passo 1 — Confirmar com 3 fontes
| Fonte | O que ver |
|---|---|
| Firewall / proxy / NetFlow | Volume de saída por host e destino; horário incomum |
| Endpoint (4688 / Sysmon 1, 3) | Comando de compactação + comando de envio |
| Disco ($MFT, arquivos recentes) | `.zip/.7z/.rar` novo grande; arquivos apagados logo depois |

## Passo 2 — Comandos de envio que denunciam
`curl`, `wget`, `Invoke-WebRequest`, `bitsadmin`, `certutil -urlcache`, `ftp`, `scp`, `rclone`, `nc`, `powershell -enc`. Procure `IP:porta` no *Process Command Line*.

## Passo 3 — Responder 5 perguntas (vão para o relatório)
1. **O quê** saiu? (arquivos, bancos, e-mails)
2. **Quanto?** (bytes, nº de arquivos)
3. **Para onde?** (IP:porta, domínio, país, serviço)
4. **Quando?** (início e fim, UTC)
5. **Dado sensível?** (pessoal, financeiro, senha) → avisar jurídico/DPO (LGPD pode exigir comunicação à ANPD e aos titulares).

## Passo 4 — Conter
- Bloquear destino no firewall/proxy (`scripts/linux/bloquear_ip.sh`, ou regra no firewall corporativo).
- Isolar o host de origem.
- Revogar credenciais/tokens usados.

## Passo 5 — Estimar o tamanho do arquivo apagado
Se o atacante apagou o `.zip` depois do envio, o `$MFT` ainda guarda o nome e o tamanho:
```
MFTECmd.exe -f "C\$MFT" --csv . --csvf mft.csv
```
Abra o CSV no **Timeline Explorer** → filtre por extensão e data → leia `FileSize` e `InUse = False`.

## Escalar
Sempre. Exfiltração confirmada é incidente de **alta severidade** e pode ter obrigação legal.
