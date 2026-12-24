# Como contribuir

Obrigado por ajudar! Este kit é para **iniciantes**, então clareza vale mais que sofisticação.

## Regras
- **Conteúdo defensivo e educacional.** Não aceitamos malware, exploits ou ferramentas ofensivas prontas.
- Linguagem simples, em português, com exemplo de uso.
- **Nada de dados reais** (empresas, clientes, senhas, IPs reais). Use faixas de documentação: `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24` ou IPs privados de laboratório.
- Scripts: somente leitura por padrão; ações que alteram o sistema precisam de **modo teste** e aviso.
- Todo script começa com o aviso de uso acadêmico (copie de um existente).
- Cite fontes em CVEs e técnicas.

## Como enviar
1. *Fork* → branch (`feat/nome` ou `fix/nome`) → *pull request* descrevendo o que mudou e **como testou** (SO, versão).
2. Scripts Bash: passe no `shellcheck`. Python: 3.8+ sem dependências externas, se possível.
3. PowerShell: informe a versão do Windows/PowerShell em que testou.

## Ideias de contribuição
Testes dos `.ps1` em Windows · novas regras Sigma · novos laboratórios · traduções · correções de CVEs/versões.
