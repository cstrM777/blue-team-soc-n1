# Boas práticas — evidências e cadeia de custódia (versão simples)

Objetivo: o que você coletou pode ser **confiado** depois (pelo N2, pela diretoria, num processo).

## Ordem de coleta (do que some mais rápido ao que dura)
1. **Memória e estado vivo**: processos, conexões, sessões logadas.
2. **Logs** que podem ser apagados (evtx, IIS, auth.log).
3. **Arquivos suspeitos** (web shell, binários) — copie, não mova.
4. **Disco**: `$MFT`, Prefetch, Amcache, registro.
5. **Rede**: firewall, proxy, DNS.

## Para cada evidência registre
| Campo | Exemplo |
|---|---|
| Quem coletou | seu nome |
| Quando (UTC) | 2026-12-18 19:42Z |
| De onde | SRV-WEB01, `C:\inetpub\wwwroot\shell.aspx` |
| Como | script X / cópia manual |
| **SHA-256** | `certutil -hashfile` / `sha256sum` |
| Onde guardada | pasta somente-leitura |

## Regras de ouro
- Trabalhe sempre em **cópia**; guarde o original intocado.
- Calcule o **hash** logo após copiar e **de novo** quando entregar (devem ser iguais).
- Guarde em local com acesso restrito. Se for sensível, **criptografe** (`scripts/linux/cripto_arquivo.sh` / `scripts/windows/Cripto-Arquivo.ps1`) e guarde a senha em cofre separado.
- Nunca execute amostra de malware em máquina de produção ou ligada à rede.
- Não "limpe" antes de coletar.
- Um arquivo por linha no registro; sem ambiguidade.

## Modelo de registro (CSV)
```
hora_utc,coletor,host,caminho,sha256,observacao
```
O `scripts/python/hashes_pasta.py` e os scripts `Hash-Arquivos` já geram nesse formato.
