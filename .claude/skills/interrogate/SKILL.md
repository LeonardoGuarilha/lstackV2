---
name: interrogate
description: Dois revisores independentes, em contexto limpo, revisam a mudança com focos diferentes. Use depois de implementar e verificar.
argument-hint: "[branch, PR ou diff]"
---

# Interrogate

Alvo: $ARGUMENTS (vazio: diff da branch atual contra a branch de destino)

Rode na sessão principal. Lance dois agentes `lstack-revisor` **em paralelo**. Passe a cada um o problema original, o diff e o caso de verificação. **Não** passe o raciocínio do implementador nem o seu.

- **revisor-coerencia:** a mudança resolve o problema que foi relatado? Trata a causa ou o sintoma? Falta algum cenário? Há código fora do escopo?
- **revisor-quebra:** o que quebra? Regressão, restrição herdada, chamadores, concorrência, dados antigos, volume, nulos, erros.

## Consolidação

Para cada achado, confira você mesmo. Classifique:

- **corrigir:** confirmado e afeta o resultado. Volta ao implementador.
- **sugestão:** melhora opcional. Mostre ao usuário.
- **descartado:** não se confirma. Diga o motivo.

Depois de qualquer mudança no código, a verificação roda de novo.
