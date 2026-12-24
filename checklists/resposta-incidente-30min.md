# Checklist — Resposta a incidente: primeiros 30 minutos

> Use em laboratório para treinar e em incidente real (com autorização). Marque e anote a hora (UTC) de cada item.

## 0–5 min · Abrir o caso
- [ ] Anotei hora (UTC), quem avisou e o alerta/sintoma
- [ ] Defini a severidade inicial (`boas-praticas/quando-escalar-n1-n2.md`)
- [ ] Avisei o N2/responsável
- [ ] Identifiquei os sistemas envolvidos e se são críticos

## 5–15 min · Preservar o que some
- [ ] Rodei `Preservar-Logs.ps1` / `preservar_logs.sh` (logs fora da máquina)
- [ ] Rodei a triagem (`Triagem-Windows.ps1` / `triagem_linux.sh`)
- [ ] **Não** desliguei nem reiniciei a máquina
- [ ] Calculei hash das evidências e preenchi a cadeia de custódia

## 15–25 min · Entender e conter (com aprovação)
- [ ] Achei o 1º sinal (hora e IP/conta de origem)
- [ ] Procurei persistência: contas, tarefas, serviços, web shell (`playbooks/persistencia.md`)
- [ ] Procurei movimento lateral (`playbooks/movimento-lateral.md`)
- [ ] Bloqueei IP/isolei host **após aprovação** (`bloquear_ip.sh`, `Isolar-Host.ps1`)
- [ ] Desabilitei (não apaguei) contas suspeitas

## 25–30 min · Comunicar
- [ ] Passagem/escalonamento preenchido (`templates/passagem-de-turno.md`)
- [ ] Anotei o que já foi feito e o que falta
- [ ] Defini o próximo ponto de contato

## Não faça
Apagar arquivos antes de copiar · rodar malware fora de VM isolada · "limpar" antes de coletar · agir em produção sem aprovação.
