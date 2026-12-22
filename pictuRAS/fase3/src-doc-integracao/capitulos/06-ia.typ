#import "../template.typ": *

= Implementação assistida por agentes de IA

== Ferramentas e configuração

#tabela(colunas: (4cm, 1fr), tamanho: 8.5pt,
  [Ferramenta], [Configuração],
  [Claude Code (Claude Opus 5.6, Anthropic)], [Sessão na _cloud_, com um clone do repositório oficial. Sem subagentes. Instruções do projeto: `AGENTS.md`.],
  [_Skill_ do repositório], [`.claude/skills/add-video-feature/SKILL.md`: os passos para acrescentar uma ferramenta de vídeo, escrita no fim a partir do que foi feito, para quem continuar.],
  [Marcação], [Os ficheiros novos têm «Written with AI assistance (Claude)» e os _commits_ têm `Co-Authored-By: Claude`.],
)

*Pedidos principais*: «Diz-me todas as funcionalidades existentes para eu escolher»; «Eu pessoalmente escolheria a dos rostos, juntar vídeos e ser possível remover trechos do meio, tipo Sony Vegas, S S Delete». A partir daqui, o agente propôs o desenho, escreveu o código e os testes e redigiu este relatório.

== Tarefas apoiadas e validação

#tab([Tarefas apoiadas por IA],
  tabela(colunas: (3cm, 1fr, 1fr, 2cm), tamanho: 8.5pt,
    [Tarefa], [O que a IA fez], [Verificação], [Evidência],
    [Escolha], [Resumiu as funcionalidades do catálogo e recomendou três], [O aluno manteve os rostos e trocou as outras duas (remover silêncios e cor com LUTs) por cortar e juntar], [Capítulo 2],
    [_Workers_ de vídeo e imagem], [Corte, união e rostos, com testes], [Testes com vídeos reais gerados pelo FFmpeg; inspeção visual de fotogramas], [`9a7aae5`],
    [Regras e envio], [`pipelineRules.js`, `mediaJobs.js` e alterações às rotas], [Testes novos e os da base, sem os alterar], [`2b074d3`],
    [Interface], [Editor de cortes, união e rostos], [Testes da lógica, verificação de tipos e uso no _browser_], [`3b00c00`],
    [Documentação], [`README.md`, `AGENTS.md`, `AUTHORS.md`, relatório], [Números retirados das execuções dos testes], [`e6eefe4`],
  ),
)

*Validação feita pelo aluno*: Construí e corri a solução completa em Docker no meu portátil, experimentei as três funcionalidades no _browser_, corri os testes automáticos do _worker_ de vídeo e fiz os cinco testes manuais TST-MAN-01 a TST-MAN-05 (capítulo 7). Passaram todos. Li também as partes principais do código das três funcionalidades, com explicações da IA.

== Análise crítica

A IA foi mais fiável onde havia uma verificação objetiva. Erros e correções durante o trabalho:

- *Intensidade baixa insuficiente*: Na primeira versão, com 10 blocos por rosto, o detetor ainda encontrava um rosto no resultado. O teste que procura rostos no vídeo final apanhou o erro e os blocos passaram a 7, 5 e 3.
- *Testes da base a falhar*: Mover duas funções para o módulo novo partiu dois testes existentes. As funções foram reexportadas do sítio antigo, em vez de se alterarem os testes.
- *Erro da base*: Ao testar vídeos rodados, descobriu-se que a base trocava as dimensões. Foi corrigido e ganhou um teste.
- *Limite do ambiente*: Na _cloud_ não foi possível construir as imagens Docker que instalam o FFmpeg. Os serviços foram testados fora do Docker; a construção completa foi feita e confirmada no portátil do aluno.

O risco principal é aceitar código que parece certo e não o saber explicar. O que me custou mais a perceber foi o código que reconhece os rostos.
