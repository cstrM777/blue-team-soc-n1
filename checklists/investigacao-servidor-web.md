# Checklist — Investigação de servidor web (IIS/Apache/Nginx)

- [ ] Logs coletados e preservados (IIS: `inetpub\logs\LogFiles\W3SVC1`; Linux: `/var/log/nginx`, `/var/log/apache2`)
- [ ] Fuso horário conferido (IIS = UTC) e relógio do servidor sincronizado
- [ ] 1ª requisição suspeita: hora, IP, URL
- [ ] Contei erros 400/404/500 do IP e achei o 1º 200 depois deles
- [ ] Procurei assinaturas: `../`, `(S(`, `/.../`, `${jndi:`, `union select`, `cmd=`
- [ ] Arquivos web novos/alterados (`.aspx .ashx .php .jsp`) desde a 1ª requisição
- [ ] Web shell: nome, tamanho, parâmetro, SHA-256 (sem executar)
- [ ] Processos filhos do servidor web (`w3wp.exe`/`httpd`/`nginx` → `cmd`/`sh`/`powershell`)
- [ ] Contas, tarefas, serviços, cron criados depois da 1ª requisição
- [ ] Conexões de saída incomuns e possível exfiltração
- [ ] Versão do software e CVEs aplicáveis (`cves/como-tratar-uma-cve.md`)
- [ ] Chaves/segredos que precisam ser trocados (senhas, machineKey, tokens)
- [ ] Relatório preenchido (`templates/relatorio-incidente.md`)

Playbook completo: `playbooks/iis-webshell-rce.md`.
