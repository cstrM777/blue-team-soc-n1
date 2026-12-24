# Playbook – Ransomware (primeiros 30 minutos)

**Sinais:** arquivos com extensão nova (`.sorry`, `.locked` etc.), nota de resgate, `vssadmin delete shadows`, `wbadmin delete`, `bcdedit` desativando recuperação, CPU/disco no máximo, compartilhamentos sendo reescritos.

## Faça agora (na ordem)
1. **Isole da rede** (EDR ou desconectar cabo/Wi-Fi). **Não desligue** (a chave pode estar na memória).
2. Avise o N2/gestor de incidentes e anote a hora.
3. **Proteja os backups:** desconecte/isole a rede de backup; confirme que há cópia offline.
4. Descubra o **paciente zero**: a máquina com o arquivo criptografado mais antigo, e quem é o dono do processo.
5. Colete: nota de resgate (foto/arquivo), 3 amostras de arquivos cifrados, nome do processo, hash do executável, `Triagem-Windows.ps1`.
6. Procure o **mutex/nome do processo** em outras máquinas (EDR, `Get-Process`) para achar o alcance.
7. Desabilite contas usadas e troque credenciais privilegiadas **depois** de isolar.

## Não faça
- Não pague nem converse com o atacante (decisão da diretoria/jurídico).
- Não rode antivírus "limpando" antes de coletar.
- Não reinicie servidores afetados sem decisão do N2.

## Perguntas para o relatório
Qual a porta de entrada (RDP exposto? e-mail? vulnerabilidade como a do IIS)? Houve **exfiltração antes** da criptografia (dupla extorsão)? Quantas máquinas? Backup íntegro?

## Recuperação (N2/TI)
Reconstruir a partir de imagem limpa, restaurar dados, **corrigir a porta de entrada antes de religar**, trocar todas as senhas, monitorar reinfecção.
