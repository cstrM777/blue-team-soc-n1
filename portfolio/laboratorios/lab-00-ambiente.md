# Lab 00 — Montar um laboratório seguro

**Objetivo:** ter um ambiente isolado onde errar não custa nada.  **Tempo:** 1–2 h  **Nível:** ⭐

## O que você precisa
- Computador com 16 GB de RAM (8 GB dá para 1–2 VMs) e ~80 GB livres.
- VirtualBox ou VMware Workstation Player (gratuitos).
- ISO do **Ubuntu Server/Desktop** e uma **VM Windows de avaliação** (Windows 10/11 ou Server Evaluation, da Microsoft).
- Opcional: VM com Wazuh ou Security Onion para ver alertas.

## Passo a passo
1. Crie a VM **Linux** (2 GB RAM, 20 GB disco) e a VM **Windows** (4 GB RAM, 50 GB).
2. Configure a rede de **ambas** como **Rede Interna** ou **Host-Only** (sem acesso à internet/LAN real). Para atualizar, ligue NAT temporariamente e depois volte para isolada.
3. Defina IPs fixos, por ex.: Linux `10.10.10.10`, Windows `10.10.10.20`.
4. Teste: `ping` entre as VMs. **Do host/rede real não deve haver acesso às VMs de ataque/teste.**
5. Instale as ferramentas: no Linux `sudo apt install openssh-server net-tools`; no Windows baixe o **Sysinternals Suite**.
6. Copie este repositório para as duas VMs (pasta compartilhada ou `git clone` com NAT temporário).
7. **Tire um snapshot** de cada VM chamado `limpo`. Volte a ele sempre que quiser repetir um lab.

## Ligar a auditoria no Windows (necessário para os labs 03–05)
Como Administrador:
```
auditpol /set /subcategory:"Process Creation" /success:enable
auditpol /set /subcategory:"Logon" /success:enable /failure:enable
auditpol /set /subcategory:"User Account Management" /success:enable /failure:enable
auditpol /set /subcategory:"Other Object Access Events" /success:enable
reg add HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System\Audit /v ProcessCreationIncludeCmdLine_Enabled /t REG_DWORD /d 1 /f
```

## Checklist de segurança do lab
- [ ] Rede isolada · [ ] Snapshot `limpo` criado · [ ] Sem dados reais nas VMs · [ ] Nenhuma VM exposta à internet

## Entregável
Um print do diagrama (pode ser desenhado à mão) mostrando as VMs, IPs e o tipo de rede. Guarde em `meu-portfolio/lab-00/`.
