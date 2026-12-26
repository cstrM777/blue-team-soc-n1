# Como montar um portfolio de SOC N1

Recrutadores querem ver **como você pensa**, não só certificados. Cada item do portfolio = 1 pasta ou 1 arquivo curto.

## O que publicar (ordem de impacto)
1. **Casos investigados** (lab): problema → evidências → conclusão → linha do tempo → recomendação. Use `casos/modelo/modelo-caso.md`. Exemplo pronto: `casos/modelo/caso-iisbleed.md`.
2. **Scripts seus** com README, exemplo de saída e aviso de uso autorizado.
3. **Regras de detecção** (Sigma/KQL/SPL) com o ataque que cada uma pega e como testou.
4. **Playbooks** próprios, mapeados ao MITRE ATT&CK.
5. **Relatórios** (`templates/relatorio-incidente.md`), sempre **sem dados reais** de empresa.

## Regras
- Nada de dados reais, IPs de clientes ou senhas. Use laboratório (IPs privados / documentação: `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`).
- Cite fontes e o que é seu.
- Mostre erros e o que aprendeu: honestidade conta.
- README com 5 linhas sobre você + links para os melhores 3 casos.
- Commits pequenos e frequentes mostram constância.

## Laboratórios gratuitos/baratos para gerar conteúdo
TryHackMe (trilha SOC Level 1), Blue Team Labs Online, CyberDefenders, LetsDefend, Security Onion (VM), Wazuh (open source), Splunk Boss of the SOC (datasets), Malware-Traffic-Analysis.net (PCAPs), Atomic Red Team (simular técnicas em VM sua).

## Checklist antes de publicar
- [ ] Sem informação sensível · [ ] Passo a passo reproduzível · [ ] Prints legíveis · [ ] Hash/IoCs de laboratório · [ ] Licença (MIT/CC0) · [ ] Texto sem erros
