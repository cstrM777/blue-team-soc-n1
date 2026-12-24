# Playbook – Phishing

## Triagem
1. Analise cabeçalhos: `From`, `Reply-To`, `Return-Path`, SPF/DKIM/DMARC.
2. Links: expanda sem clicar (urlscan.io, VirusTotal); atenção a domínios parecidos (typosquatting).
3. Anexos: hash no VirusTotal; nunca abrir no seu computador; usar sandbox.
4. Quantos destinatários receberam? Alguém clicou/abriu? (logs de proxy/EDR/e-mail)

## Ações
- Remover o e-mail de todas as caixas (purge), bloquear remetente/domínio/URL.
- Usuário clicou: verificar processos e downloads no endpoint, redefinir senha, revogar sessões; se digitou credenciais → tratar como conta comprometida.
- Anexo executado: isolar host e escalar.
- Orientar o usuário (sem culpá-lo) e registrar o IOC.

## IOCs a registrar
Remetente, assunto, URLs, domínios, IPs, hashes, horário, usuários afetados.
