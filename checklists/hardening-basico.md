# Hardening Básico

## Windows
- [ ] LAPS ou equivalente para admin local
- [ ] SMBv1 desativado; NTLMv1 bloqueado; LLMNR/NBT-NS desativados
- [ ] Firewall do Windows ativo nos 3 perfis
- [ ] Auditoria avançada habilitada (logon, criação de processo, mudança de contas)
- [ ] Log de PowerShell (Script Block Logging) habilitado
- [ ] Sysmon com configuração revisada
- [ ] BitLocker em notebooks; RDP somente via VPN/NLA
- [ ] Defender/EDR com proteção contra adulteração

## Linux
- [ ] SSH: sem login root, preferir chave, `MaxAuthTries` baixo, restringir usuários
- [ ] Atualizações automáticas de segurança
- [ ] `sudo` revisado; sem NOPASSWD desnecessário
- [ ] auditd/journald configurados e enviados ao SIEM
- [ ] fail2ban ou equivalente
- [ ] Serviços desnecessários desativados; portas conferidas com `ss -tulpn`
- [ ] Permissões de arquivos sensíveis (`/etc/shadow`, chaves SSH)

## Rede
- [ ] Regras de firewall documentadas e revisadas periodicamente
- [ ] Segmentação TI/OT e gerenciamento em VLAN própria
- [ ] Bloqueio de saída (egress) padrão para servidores
- [ ] DNS filtrado e logado

## Identidade
- [ ] MFA em VPN, e-mail, admin e contas privilegiadas
- [ ] Contas inativas desativadas; revisão trimestral de privilégios
- [ ] Contas de serviço com senha longa/gerenciada e menor privilégio
