#import "../template.typ": *
#import "../diagramas.typ": *

= Arquitetura e integração

#show figure.where(kind: table): set block(breakable: false)

== Vista de componentes

#figure(componentes, caption: [Componentes novos e alterados face ao repositório oficial], kind: image) <fig-comp>

O estilo da base mantém-se: o `projects` orquestra, o RabbitMQ distribui e os _workers_ em Python processam. Há um único serviço novo, `blur_faces_tool`, para as imagens. O corte, a união e os rostos em vídeo vivem no `video_tool`. O `apiGateway`, o `users`, o `img_storage` e o nginx não mudaram.

== Regras no _pipeline_ e no lote

#figure(ordem, caption: [Ordem fixa das ferramentas], kind: image) <fig-ordem>

- Uma ferramenta nova é colocada no seu lugar, qualquer que seja o momento em que é adicionada; uma reordenação inválida é recusada.
- O corte vem primeiro porque usa os tempos do vídeo original, os mesmos que o utilizador vê no editor. Os rostos vêm a seguir porque, depois de rodar, recortar ou passar a preto e branco, o detetor podia falhar.
- Cada imagem é um trabalho próprio. Cada vídeo é uma mensagem com o seu _pipeline_. Uma união é *uma* mensagem com todos os vídeos escolhidos.
- A pré-visualização mostra os primeiros 3 s já com os cortes; numa união, os primeiros segundos de cada vídeo.

== Sequência: juntar vídeos

#figure(sequencia-uniao, caption: [UC-F3-02: do _Apply_ ao resultado], kind: image) <fig-seq>

== Decisões arquiteturais

#tab([DA-01 — Corte e união dentro do `video_tool`],
  tabela-campos(
    [Requisitos], [REQ-F3-CUT-004, REQ-F3-CUT-007, REQ-F3-JOIN-002],
    [Contexto], [Na base, um vídeo recebe todos os efeitos numa só mensagem e é descodificado e codificado uma vez.],
    [Decisão], [Implementar os dois como módulos do `video_tool` (`timeline.py` e `join.py`), sem filas novas.],
    [Alternativas], [Um _microserviço_ por ferramenta, como nas imagens e como fez o PL3-G1 com o `video_render`: cada passo recodificava o vídeo e obrigava a encadear mensagens.],
    [Consequências], [Cortar não acrescenta codificações. Em contrapartida, uma união longa ocupa o único `video_tool` e atrasa os outros vídeos em fila, limitação que já existia.],
  ),
)

#tab([DA-02 — Código dos rostos partilhado, em dois _workers_],
  tabela-campos(
    [Requisitos], [REQ-F3-FACE-001, REQ-F3-FACE-005],
    [Contexto], [A ferramenta aplica-se a imagens e vídeos, que a base processa por caminhos diferentes.],
    [Decisão], [Um módulo comum, `Tools/utils/faces.py`, usado pelo novo `blur_faces_tool` (imagens) e pelo `video_tool` (vídeos). O modelo YuNet (230 KB, licença MIT) está no repositório.],
    [Alternativas], [Um serviço só para rostos em vídeo (PL2-G5): mais uma codificação e outra fila. Um serviço externo: enviaria rostos para fora. Um modelo maior (YOLO, RetinaFace): mais lento em CPU, com pesos a descarregar.],
    [Consequências], [O comportamento é igual nos dois casos. O limiar tem de ser configurado igual nos dois serviços.],
  ),
)

#tab([DA-03 — A união como último passo e numa só mensagem],
  tabela-campos(
    [Requisitos], [REQ-F3-JOIN-001, REQ-F3-JOIN-002, REQ-F3-JOIN-005, REQ-F3-PIPE-002],
    [Contexto], [O _pipeline_ da base transforma cada ficheiro noutro; a união transforma vários num.],
    [Decisão], [A mensagem leva a lista `join`, com o ficheiro e o _pipeline_ de cada vídeo. O resultado fica associado ao primeiro.],
    [Alternativas], [Processar cada vídeo e juntar no fim, coordenado pelo `projects`: exigia estado de espera entre mensagens e limpeza de falhas parciais. Uma linha temporal com vários vídeos (PL3-G1): modelo paralelo ao _pipeline_ existente.],
    [Consequências], [Tudo ou nada, sem estado intermédio. Nenhuma ferramenta pode vir depois da união, e se o _worker_ parar a meio recomeça do início.],
  ),
)

#tab([DA-04 — Regras do _pipeline_ num só módulo],
  tabela-campos(
    [Requisitos], [REQ-F3-CUT-005, REQ-F3-PIPE-001 a REQ-F3-PIPE-003],
    [Contexto], [A base validava só a extração de fotogramas, em cada rota.],
    [Decisão], [`pipelineRules.js` reúne forma, unicidade, ordem e incompatibilidades. Todas as rotas que alteram ou executam o _pipeline_ chamam `validatePipeline`. O _worker_ volta a validar os parâmetros.],
    [Alternativas], [Validar só no frontend: a API ficava desprotegida. Validar só no _worker_: o erro chegava depois de gastar a operação.],
    [Consequências], [O pedido inválido é recusado antes de entrar na fila. Os limites existem em JavaScript e em Python e têm de ser alterados nos dois.],
  ),
)

#tab([DA-05 — Cortar por número de fotograma],
  tabela-campos(
    [Requisitos], [REQ-F3-CUT-004, REQ-F3-CUT-006],
    [Contexto], [Cortar imagem e som em instantes ligeiramente diferentes acumula desvio a cada corte.],
    [Decisão], [Os instantes são arredondados à grelha de fotogramas. A imagem é escolhida por número de fotograma e o som é cortado nos mesmos instantes, com transições de 5 ms para evitar estalidos.],
    [Alternativas], [Copiar os fluxos sem recodificar: rápido, mas só corta em fotogramas-chave, que podem estar a segundos do ponto pedido.],
    [Consequências], [Precisão de um fotograma. Obriga a recodificar.],
  ),
)
