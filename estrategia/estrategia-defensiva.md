# Estratégia Defensiva em Fases

Princípio: o atacante só precisa acertar uma vez; a defesa ganha por **camadas, visibilidade e velocidade de resposta**.

## 1. Preparar (antes do incidente)
- Inventário de ativos (o que existe, quem é dono, quão crítico é). Sem inventário não há defesa.
- Logs centralizados no SIEM, relógios sincronizados (NTP) e retenção definida.
- Contatos de escalonamento, canal de crise e playbooks impressos/offline.
- Backups testados, com cópia offline/imutável.
- Baseline: saiba o que é "normal" (processos, portas, horários, contas).

## 2. Endurecer (reduzir superfície)
**Identidade**
- MFA em tudo que é exposto e em contas privilegiadas (preferir FIDO2/app, evitar SMS).
- Senhas longas (frases-senha), únicas, em cofre corporativo; proibir reutilização.
- Contas administrativas separadas das de uso diário; princípio do menor privilégio.
- Gerenciar senhas de admin local (LAPS no Windows) para impedir movimentação lateral com a mesma senha.
- Desativar protocolos legados: NTLMv1, SMBv1, LLMNR/NBT-NS onde possível.
- Reduzir o valor de hashes roubados: Credential Guard, restrição de logon de admins em estações, grupo Protected Users.

**Rede**
- Firewall em modelo *deny by default*; liberar só o necessário e documentar cada regra.
- Segmentar (usuários, servidores, OT, visitantes). Restringir RDP/SSH/WinRM por origem.
- Nenhum serviço de administração exposto à internet sem VPN/MFA.
- Filtro DNS e proxy com bloqueio de categorias maliciosas.

**Endpoint/Servidor**
- Patch por prioridade: vulnerabilidades exploradas ativamente (CISA KEV) primeiro.
- Desligar serviços e portas desnecessários; remover software não usado.
- EDR/antivírus ativo com proteção contra adulteração; allowlisting de aplicações onde viável.
- Desativar macros vindas da internet; bloquear execução a partir de pastas temporárias quando possível.

## 3. Monitorar (visibilidade)
Mínimo viável por camada:
- **Identidade:** logons falhos/bem-sucedidos, criação de contas, mudanças em grupos privilegiados.
- **Rede:** conexões de saída incomuns, DNS anômalo, varreduras internas, beacons periódicos.
- **Endpoint:** criação de processos (Sysmon/EDR), PowerShell, tarefas agendadas, serviços novos.
- **Integridade:** alteração em arquivos críticos, chaves de Run, binários de sistema.
- **Disponibilidade:** serviços críticos caindo podem ser sinal de ataque (ransomware, sabotagem).
Regra de ouro: alerta sem dono e sem playbook vira ruído. Ajuste regras com base em falsos positivos.

## 4. Responder (contenção e erradicação)
1. **Detectar e confirmar** (é verdadeiro positivo?).
2. **Conter:** isolar host no EDR, bloquear IP/domínio/hash, desabilitar conta, revogar tokens/sessões.
3. **Avaliar alcance:** que contas, hosts e dados foram tocados? Procure movimento lateral.
4. **Erradicar:** remover persistência (tarefas, serviços, chaves Run, contas, chaves SSH, webshells), malware e backdoors; corrigir a falha explorada.
5. **Preservar evidências** antes de limpar quando possível (memória, logs, imagem).
6. **Documentar** linha do tempo e ações em relatório de incidente.

## 5. Recuperar e melhorar
- Restaurar a partir de backup confiável; validar integridade antes de voltar à produção.
- Redefinir credenciais expostas **e** as críticas por precaução (incluindo contas de serviço e chaves/API tokens). Em compromisso de domínio, considerar redefinição dupla do KRBTGT.
- Monitoramento reforçado nos ativos afetados por algumas semanas.
- Lições aprendidas: o que falhou na prevenção, detecção e resposta? Atualize regras e playbooks.

## Mapeamento rápido para MITRE ATT&CK
| Tática | Pergunta do N1 |
|---|---|
| Acesso inicial | Veio de phishing, VPN, serviço exposto? |
| Execução | Que processo/script rodou e quem o iniciou? |
| Persistência | Há tarefa, serviço, Run key, conta ou chave SSH nova? |
| Escalonamento | Algum usuário entrou em grupo de admin? |
| Evasão | Logs apagados, antivírus desligado? |
| Credenciais | Acesso ao LSASS, dump de SAM, brute force? |
| Movimento lateral | RDP/SMB/WinRM entre hosts incomuns? |
| Exfiltração | Volume de saída anormal, upload para nuvem pessoal? |
| Impacto | Criptografia em massa, deleção de backups? |
