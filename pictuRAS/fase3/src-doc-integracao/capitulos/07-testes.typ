#import "../template.typ": *

= Testes e rastreabilidade

== Estratégia e ambiente

- *Unitários e de integração do _worker_* (pytest): usam FFmpeg real e vídeos gerados no próprio teste, e verificam o ficheiro produzido (duração, cores, som, rostos).
- *Regras e mensagens* (`node --test`): validação, ordem, quotas e a mensagem enviada ao _worker_.
- *Lógica da linha temporal* (`node --test`): dividir, apagar, saltar partes e limites.
- *Ponta a ponta*: aplicação completa controlada pelo Playwright no Chromium, com registo, carregamento, edição, _Apply_ e _download_.

Ambiente: Linux, 4 CPU a 2,1 GHz, 15 GB de RAM, sem GPU, Python 3.13, Node 22, em 22 de dezembro de 2026. Nos testes de ponta a ponta, MongoDB, RabbitMQ, SeaweedFS e nginx correram em Docker e os serviços do PictuRAS diretamente na máquina. A solução completa em Docker foi construída e testada no portátil do aluno.

== Resultados

#tab([Testes automáticos],
  tabela(colunas: (1fr, 1.8cm, 1.8cm, 1.8cm, 2.4cm), tamanho: 8.5pt,
    [Conjunto], [Da base], [Novos], [Total], [Resultado],
    [`Tools/video` (pytest)], [74], [53], [127], [Passam todos],
    [`Tools/blur_faces` (pytest)], [-], [11], [11], [Passam todos],
    [`projects` (node)], [8], [14], [22], [Passam todos],
    [`frontend` (node)], [-], [8], [8], [Passam todos],
    [*Total*], [*82*], [*86*], [*168*], [],
  ),
)

#tab([Testes novos],
  tabela(colunas: (2.6cm, 1fr, 3.7cm), tamanho: 8.5pt,
    [ID], [O que verifica], [Ficheiro],
    [TST-CUT-01], [Partes a manter, limites, arredondamento a fotogramas e parâmetros inválidos], [`test_remove_segments.py`],
    [TST-CUT-02], [O trecho desaparece da imagem e do som; o primeiro fotograma é o certo], [`test_remove_segments.py`],
    [TST-CUT-03], [Muitos cortes: diferença entre som e imagem < 50 ms], [`test_remove_segments.py`],
    [TST-CUT-04], [Corte com `trim`, velocidade e efeitos; sem som; pré-visualização; falha sem deixar ficheiros], [`test_remove_segments.py`],
    [TST-CUT-05], [Dividir, apagar, repor, saltar partes e limites no editor], [`video-cuts.test.mjs`],
    [TST-JOIN-01], [Ordem dos vídeos e edição própria de cada um], [`test_join.py`],
    [TST-JOIN-02], [Tamanhos, taxas e som diferentes; nenhum com som], [`test_join.py`],
    [TST-JOIN-03], [Vídeo inválido, 0, 1 ou 11 vídeos; originais intactos], [`test_join.py`],
    [TST-JOIN-04], [Limite de duração, mensagem única, nome sem colisões e contagem de operações], [`pipeline-rules.test.js`],
    [TST-FACE-01], [Nenhum rosto detetável no vídeo, nas 6 combinações de estilo e intensidade], [`test_blur_faces.py` (vídeo)],
    [TST-FACE-02], [Só o rosto muda; continua tapado depois de se perder; contagem de rostos], [`test_blur_faces.py` (vídeo)],
    [TST-FACE-03], [Imagens PNG, JPEG e WebP, fotografia rodada, transparência, sem rostos], [`test_blur_faces.py` (imagem)],
    [TST-FACE-04], [Erros comunicados, _ack_ depois da resposta, mensagens ilegíveis], [`test_blur_faces.py` (imagem)],
    [TST-PIPE-01], [Ordem fixa, unicidade, incompatibilidades e parâmetros], [`pipeline-rules.test.js`],
    [TST-PIPE-02], [Apagar um vídeo limpa os cortes e a união; imagens ignoram corte e união], [`pipeline-rules.test.js`],
    [TST-REG-01], [Os 82 testes da base, sem alterações], [vários],
    [TST-REG-02], [Vídeo de telemóvel rodado mantém a orientação], [`test_video_processor.py`],
    [TST-E2E-01], [No _browser_: cortar 3 s de um vídeo de 10 s, desfazer e refazer, reproduzir, gravar e reabrir], [Playwright],
    [TST-E2E-02], [Vídeo cortado junto a outro de 8 s, com rostos desfocados, e uma imagem no mesmo lote], [Playwright],
    [TST-E2E-03], [Pedidos à API recusados: 8 casos inválidos, perfil anónimo e união de 70 s em perfil de 60 s], [Playwright (API)],
    [TST-E2E-04], [Aviso quando um vídeo não tem rostos], [Playwright],
    [TST-DOCKER-01], [Construção e arranque completos com `docker compose up -d --build`], [Manual, no portátil do aluno],
    [TST-MAN-01], [Vídeo real com pessoas em movimento: os rostos ficam tapados], [Manual],
    [TST-MAN-02], [Vídeo de telemóvel ao alto, cortado e junto a um deitado: orientação e proporções corretas], [Manual],
    [TST-MAN-03], [Som e imagem sincronizados depois do corte, a ouvir o resultado], [Manual],
    [TST-MAN-04], [Conta gratuita com união acima de 60 s: recusada com o motivo], [Manual],
    [TST-MAN-05], [Regressão: brilho numa imagem e `trim` num vídeo], [Manual],
  ),
) <tab-tst>

No TST-E2E-02 o resultado foi um vídeo de 15,0 s (7 s + 8 s), com imagem e som da mesma duração, e a imagem com o rosto tapado (@fig-res). Em todos os casos do TST-E2E-03 o servidor respondeu 400 ou 403 com o motivo. Os testes manuais foram feitos pelo aluno a 22 de dezembro de 2026, com a solução completa em Docker, e passaram todos.

#figure(image("../images/cortar.png", width: 62%), caption: [Editor de cortes depois de S, S, Delete (TST-E2E-01)])
#figure(image("../images/juntar.png", width: 62%), caption: [Escolha dos vídeos e da ordem (TST-E2E-02)])
#figure(image("../images/resultado.png", width: 62%), caption: [Resultados: imagem e vídeo junto, com o rosto tapado. Fotografia de teste da NASA, de domínio público]) <fig-res>

== Desempenho

#tab([Tempo de processamento de um vídeo de 10 s, 720p, 30 fps (3 execuções)],
  tabela(colunas: (1fr, 3.4cm, 1fr), tamanho: 8.5pt,
    [Operação], [Tempo (s)], [Leitura],
    [Brilho (referência da base)], [3,6 a 3,8], [-],
    [Cortar 1 trecho], [2,3 a 2,4], [Mais rápido do que a referência: há menos vídeo para codificar],
    [Cortar 20 trechos], [2,2 a 2,4], [O número de cortes não pesa],
    [Juntar 2 vídeos de 10 s], [3,8 a 3,9], [Resultado de 20 s],
    [Desfocar rostos], [13,5 a 19,0], [Até 1,9 × a duração; cumpre o limite de 3 ×],
  ),
)

São medições de um só vídeo, sem outros trabalhos em curso, e servem apenas para verificar os critérios.

== Matriz de rastreabilidade

#tab([Requisito, componente, teste e resultado],
  tabela(colunas: (3.2cm, 1fr, 4.6cm, 1.8cm), tamanho: 8.5pt,
    [Requisito], [Componentes], [Testes], [Resultado],
    [REQ-F3-CUT-001], [`cut-tool.tsx`, `video-cuts.ts`], [TST-CUT-05, TST-E2E-01], [Passa],
    [REQ-F3-CUT-002], [`cut-tool.tsx`, `video-cuts.ts`], [TST-CUT-05, TST-E2E-01], [Passa],
    [REQ-F3-CUT-003], [`cut-tool.tsx`], [TST-E2E-01], [Passa],
    [REQ-F3-CUT-004], [`timeline.py`, `video_processor.py`], [TST-CUT-02, TST-CUT-04], [Passa],
    [REQ-F3-CUT-005], [`pipelineRules.js`, `timeline.py`], [TST-CUT-01, TST-PIPE-01, TST-E2E-03], [Passa],
    [REQ-F3-CUT-006], [`timeline.py`, `video_processor.py`], [TST-CUT-03, TST-MAN-03], [Passa],
    [REQ-F3-CUT-007], [`video_processor.py`], [Secção 7.3], [Cumpre],
    [REQ-F3-JOIN-001], [`join.py`, `join-tool.tsx`], [TST-JOIN-01, TST-E2E-02], [Passa],
    [REQ-F3-JOIN-002], [`join.py`, `mediaJobs.js`], [TST-JOIN-01, TST-JOIN-04, TST-E2E-02], [Passa],
    [REQ-F3-JOIN-003], [`join.py`], [TST-JOIN-02, TST-MAN-02], [Passa],
    [REQ-F3-JOIN-004], [`pipelineRules.js`, `projects.js`], [TST-JOIN-04, TST-E2E-03, TST-MAN-04], [Passa],
    [REQ-F3-JOIN-005], [`join.py`], [TST-JOIN-03], [Passa],
    [REQ-F3-FACE-001], [`faces.py`, `effects.py`, `blur_faces.py`], [TST-FACE-01 a TST-FACE-03, TST-E2E-02, TST-MAN-01], [Passa],
    [REQ-F3-FACE-002], [`pipelineRules.js`, `faces.py`], [TST-FACE-01, TST-PIPE-01, TST-E2E-03], [Passa],
    [REQ-F3-FACE-003], [`projects.js`, `wsGateway`, `page.tsx`], [TST-FACE-03, TST-E2E-04], [Passa],
    [REQ-F3-FACE-004], [`projects.js`], [TST-E2E-03], [Passa],
    [REQ-F3-FACE-005], [`faces.py`], [TST-FACE-01; inspeção do código pelo agente], [Passa],
    [REQ-F3-FACE-006], [`faces.py`, `effects.py`], [Secção 7.3], [Cumpre],
    [REQ-F3-PIPE-001], [`pipelineRules.js`], [TST-PIPE-01], [Passa],
    [REQ-F3-PIPE-002], [`pipelineRules.js`], [TST-PIPE-01, TST-E2E-03], [Passa],
    [REQ-F3-PIPE-003], [`pipelineRules.js`, `projects.js`], [TST-PIPE-02], [Passa],
    [REQ-F3-PIPE-004], [`video.py`, `blur_faces.py`], [TST-FACE-04; TST-REG-01], [Passa],
    [REQ-F3-PIPE-005], [todos], [TST-REG-01, TST-MAN-05], [Passa],
  ),
)

== Limitações e defeitos conhecidos

- Rostos de perfil, muito pequenos ou parcialmente tapados podem não ser detetados. A interface avisa para confirmar o resultado. Os testes usam poucas pessoas, pelo que não medem a taxa de deteção em geral.
- As matrículas não são tapadas.
- As operações de vídeo não são devolvidas quando o trabalho falha ou é cancelado (comportamento da base).
- Uma união ou uma desfocagem longa atrasa os restantes vídeos, porque há um só `video_tool`.
- Os testes de ponta a ponta foram executados uma vez, com _scripts_ que não fazem parte do repositório.
