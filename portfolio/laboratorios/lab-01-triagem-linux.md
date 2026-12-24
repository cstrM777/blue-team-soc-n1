# Lab 01 — Triagem em Linux: ache o que foi "plantado"

**Objetivo:** usar o script de triagem e encontrar sinais de persistência.  **Tempo:** 1 h  **Nível:** ⭐
**VM:** Linux do Lab 00 (restaure o snapshot `limpo` ao terminar).

## Preparação (você faz o papel do "atacante fictício" na SUA VM)
```bash
sudo useradd -m svcbackup                                   # conta suspeita
echo '*/5 * * * * root echo lab >> /tmp/.lab_marker' | sudo tee /etc/cron.d/atualiza-sistema   # cron suspeito
touch /tmp/.oculto_lab                                      # arquivo escondido
```

## Passo a passo
1. `cd scripts/linux && sudo ./triagem_linux.sh`
2. Abra a pasta/arquivos gerados e responda às perguntas abaixo.
3. Rode também: `sudo ./auditoria_contas_linux.sh` e `sudo ./permissoes_perigosas.sh`.
4. Confira o `SHA256SUMS.txt` (integridade da coleta).

## Perguntas
1. Que conta foi criada e quando? 2. Que arquivo de cron é suspeito e o que ele faz? 3. Em qual arquivo da coleta você viu cada achado? 4. O que você **não** deve fazer antes de documentar?

<details><summary>Gabarito</summary>

1. `svcbackup` (veja `/etc/passwd`, `last`, data do `/home/svcbackup`; `auditoria_contas_linux.sh`).
2. `/etc/cron.d/atualiza-sistema` — nome que imita rotina do sistema; grava em `/tmp` a cada 5 min (arquivo de cron do sistema e `13_arquivos_recentes`).
3. Contas: `auditoria_contas_linux.sh`; cron: `09_cron_sistema.txt`; arquivos recentes: `13_arquivos_recentes.txt`.
4. Apagar ou alterar — primeiro copiar, registrar caminho, dono, data e hash; depois desabilitar (não apagar) com aprovação.
</details>

## Limpeza
`sudo userdel -r svcbackup; sudo rm -f /etc/cron.d/atualiza-sistema /tmp/.oculto_lab /tmp/.lab_marker` (ou volte ao snapshot).

## Entregável
`lab-01.md` com: o que achou, comando usado, trecho de saída (print) e **o que faria a seguir**.
