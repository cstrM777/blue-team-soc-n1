# Checklist de Triagem N1 (por alerta)

- [ ] Qual regra disparou e por quê? (entenda a lógica antes de decidir)
- [ ] Horário (UTC/local) e janela de tempo investigada
- [ ] Ativo: dono, criticidade, ambiente (prod, OT, dev)
- [ ] Usuário/conta: privilegiada? comportamento normal?
- [ ] IOCs enriquecidos (IP, domínio, hash, URL)
- [ ] Eventos relacionados antes e depois (±30 min)
- [ ] Outros ativos com o mesmo padrão?
- [ ] Classificação: Verdadeiro Positivo / Falso Positivo / Benigno / Inconclusivo
- [ ] Severidade e prioridade
- [ ] Ação tomada ou escalonamento (com evidências anexadas)
- [ ] Ticket documentado: quem, o quê, quando, onde, como, ação
- [ ] Sugestão de ajuste de regra se falso positivo recorrente

## Quando escalar para N2 imediatamente
Conta privilegiada envolvida · execução confirmada de malware · exfiltração · movimento lateral · logs apagados · ativo crítico/OT afetado · dúvida com impacto potencial alto.

## Passagem de turno
Alertas abertos, incidentes em curso, IOCs novos, bloqueios feitos, pendências e quem aguarda retorno.
