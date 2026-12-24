# Lab 06 — Hash e criptografia de evidências

**Objetivo:** provar que um arquivo não mudou (hash), detectar alteração e proteger evidência com senha.  **Tempo:** 45 min  **Nível:** ⭐

> ⚠️ Use arquivos de teste, nunca dados reais. Veja [`AVISO.md`](../../AVISO.md).

## Passo a passo
1. Crie uma pasta `evidencias_lab/` e dentro um arquivo `log_teste.txt` com algumas linhas.
2. **Gere o hash:** Linux `./scripts/linux/hash_arquivos.sh gerar evidencias_lab lista.sha256` · Windows `.\scripts\windows\Hash-Arquivos.ps1 -Caminho .\evidencias_lab -Saida hashes.csv` · Python `python3 scripts/python/hashes_pasta.py evidencias_lab --coletor "Seu Nome"`.
3. **Altere** uma letra no `log_teste.txt` e adicione um arquivo novo.
4. **Confira:** `./scripts/linux/hash_arquivos.sh conferir lista.sha256` ou `-Comparar hashes_antigo.csv` (mostra NOVOS / ALTERADOS).
5. **Cifre** o arquivo: Linux `./scripts/linux/cripto_arquivo.sh cifrar log_teste.txt` · Windows `.\scripts\windows\Cripto-Arquivo.ps1 -Modo Cifrar -Arquivo .\log_teste.txt`.
6. Tente **decifrar com senha errada** (deve falhar) e depois com a certa; compare o hash do resultado com o original.
7. Registre a cadeia de custódia (`boas-praticas/evidencias-e-cadeia-de-custodia.md`).

## Perguntas
1. O que mudou no hash ao alterar uma letra? 2. Por que cifrar a evidência antes de enviar? 3. Onde guardar a senha? 4. Por que conferir o hash depois da transferência?

<details><summary>Gabarito</summary>

1. O hash muda **completamente** (mesmo com 1 caractere).
2. Para que só quem tem a senha leia (evidências podem ter dados sensíveis).
3. Em cofre de senhas, por canal **separado** do arquivo; sem a senha não há recuperação.
4. Para provar que o arquivo recebido é idêntico ao coletado (integridade).
</details>

## Entregável
Registro de custódia (CSV ou tabela): hora UTC · coletor · caminho · SHA-256 · observação.
