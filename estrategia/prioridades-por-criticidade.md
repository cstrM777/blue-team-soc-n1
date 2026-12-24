# Prioridades por criticidade — o que fazer primeiro quando tudo está pegando fogo

Use quando há um incidente real ou um exercício (red team × blue team). A lista vai do **mais crítico (P0)** ao menos urgente. Tempo = meta para um time pequeno.

> Princípio: **primeiro pare o sangramento, depois cure.** Cada item abaixo cobre a decisão, o motivo e a ferramenta simples.

| Prio | Ação | Meta | Por quê | Ferramenta simples |
|---|---|---|---|---|
| **P0** | **Guardar evidência volátil e logs** | 0–10 min | Atacante apaga rastro; memória some ao desligar | `Preservar-Logs.ps1`, `Triagem-Windows.ps1`, `preservar_logs.sh` |
| **P0** | **Fechar a porta de entrada** (firewall, bloquear IP, tirar serviço da internet) | 0–15 min | Sem isso o atacante entra de novo enquanto você limpa | `bloquear_ip.sh`, regra de firewall, WAF |
| **P1** | **Credenciais críticas** (AD/admin, root, serviços, banco) | 10–40 min | Credencial roubada = acesso "legítimo", muito mais difícil de detectar | Frase-senha longa (20+), única; `Auditoria-Contas.ps1` |
| **P1** | **Contas e grupos novos** | 10–40 min | Atacante cria conta e a coloca em admin | `Get-LocalUser`, `4720/4732`; desabilitar (não apagar) |
| **P2** | **Fechar portas e serviços que não deveriam existir** | 30–60 min | Reduz onde o atacante pode voltar | `scan_portas.sh`, `Scan-Portas.ps1`, `ss -tulpn` |
| **P2** | **Aplicar patch da vulnerabilidade explorada** | 30–120 min | Se não corrigir, ele repete o ataque | Windows Update, `apt`, `yum`; ver `cves/` |
| **P3** | **Caçar persistência** (tarefas, serviços, chaves SSH, web shell) | 1–3 h | Atacante deixa "plano B" | `persistencia.md`, Autoruns |
| **P3** | **Conferir movimento lateral** | 1–3 h | Ele pode já estar em outras máquinas | `movimento-lateral.md` |
| **P4** | **Monitoramento mínimo** (serviços, conexões, logs-chave) | contínuo | Saber se ele voltou | `Conexoes-Ativas`, alertas 4625/4720/1102 |
| **P5** | **Limpar e restaurar** (remover malware, reverter configuração, restaurar backup) | 3–8 h | Só depois de entender o alcance | `playbooks/ransomware-inicial.md` |
| **P6** | **Trocar senhas de novo** | após limpar | Pode ter sido capturada por keylogger/dump | Mesma regra de P1 |
| **P7** | **Relatório e lições aprendidas** | até 24–72 h | Evita repetir e protege juridicamente | `templates/relatorio-incidente.md` |

## Como decidir o que é "crítico" (inventário em 5 minutos)
Pergunte para cada sistema: **se cair/vazar, o que acontece?**

| Nível | Exemplos | Tratar como |
|---|---|---|
| Crítico | Controlador de domínio, banco de clientes, servidor de backup, servidor web exposto | P0/P1 primeiro |
| Alto | Servidor de arquivos, e-mail, VPN | P1/P2 |
| Médio | Estações de usuários admin | P2/P3 |
| Baixo | Impressora, estação comum | P4+ |

## Regra do firewall (com cuidado)
1. Se possível, comece **bloqueando tudo de entrada**, liberando só o necessário (deny by default). Em produção, **avise antes** — pode derrubar serviço legítimo.
2. Faça isso **ao mesmo tempo** que a troca de senhas, não depois.
3. Documente cada regra liberada (quem pediu, por quê).

## Senhas: o mínimo que funciona
- 20+ caracteres (frase-senha), diferente em cada sistema.
- Prioridade: AD/admin > root > contas de serviço > banco > usuários.
- Senha padrão de fábrica = tratar como já conhecida pelo atacante.
- Reutilização é o erro mais comum: uma senha roubada abre vários sistemas.
- Hash roubado pode ser usado **sem quebrar a senha** (pass-the-hash) → trocar a senha invalida esse hash.
- Onde der: MFA, LAPS (senha de admin local única por máquina), Credential Guard.

## Quando não souber o que fazer
1. Pare. 2. Anote o que viu. 3. Chame o N2. Agir sem entender pode apagar evidência.
